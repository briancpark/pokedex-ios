import Foundation
import FoundationModels

/// Generates Pokedex entries using Apple Foundation Models with optional trained adapter.
/// Supports streaming output for live typing animation.
/// Caches the compiled adapter so it only compiles once per app launch.
actor PokedexLLMService {
    private var cachedModel: SystemLanguageModel?
    private var cachedAdapterLoaded = false

    private let instructions = """
    You are a Pokemon Pokedex. When given a Pokemon name, respond with a concise Pokedex entry including:
    - The Pokemon's National Dex number and species category
    - Its type(s)
    - A brief description (like official Pokedex flavor text)
    - Key abilities
    - Base stats summary
    - Evolution info if applicable
    Keep responses informative but concise, like a real Pokedex device.
    """

    /// Get or create the model with compiled adapter (cached after first call).
    private func getModel(useAdapter: Bool) async -> SystemLanguageModel? {
        // Return cached model if adapter preference hasn't changed
        if let cached = cachedModel, cachedAdapterLoaded == useAdapter {
            return cached
        }

        let model = SystemLanguageModel.default
        guard model.isAvailable else {
            print("[FM] System language model NOT available")
            if case .unavailable(let reason) = model.availability {
                switch reason {
                case .deviceNotEligible:
                    print("[FM] Reason: Device not eligible for Apple Intelligence")
                case .appleIntelligenceNotEnabled:
                    print("[FM] Reason: Apple Intelligence not enabled in Settings")
                case .modelNotReady:
                    print("[FM] Reason: Model not ready (still downloading?)")
                @unknown default:
                    print("[FM] Reason: Unknown (\(reason))")
                }
            }
            return nil
        }

        var sessionModel: SystemLanguageModel = .default
        if useAdapter {
            if let adapterURL = Bundle.main.url(forResource: "pokedex", withExtension: "fmadapter") {
                print("[FM] Found adapter at: \(adapterURL.path)")
                do {
                    print("[FM] Compiling adapter (first time only)...")
                    let adapter = try SystemLanguageModel.Adapter(fileURL: adapterURL)
                    try await adapter.compile()
                    sessionModel = SystemLanguageModel(adapter: adapter)
                    print("[FM] Adapter compiled and cached")
                } catch {
                    print("[FM] Adapter compile FAILED: \(error)")
                }
            } else {
                print("[FM] Adapter NOT found in bundle")
            }
        }

        cachedModel = sessionModel
        cachedAdapterLoaded = useAdapter
        return sessionModel
    }

    /// Generate a Pokedex entry with streaming — calls onToken for each chunk of text.
    func generateEntryStreaming(
        for pokemonName: String,
        useAdapter: Bool,
        onToken: @Sendable @escaping (String) -> Void
    ) async -> String? {
        print("[FM] Generating for: \(pokemonName)")

        guard let model = await getModel(useAdapter: useAdapter) else {
            print("[FM] Model unavailable")
            return nil
        }

        // Create a fresh session each time (sessions accumulate conversation history)
        let session = LanguageModelSession(model: model, instructions: instructions)

        do {
            let prompt = "Tell me about \(pokemonName)."
            print("[FM] Sending prompt...")
            let stream = session.streamResponse(to: prompt)

            var fullText = ""
            var tokenCount = 0
            for try await partial in stream {
                let newContent = partial.content
                if newContent.count > fullText.count {
                    let delta = String(newContent.dropFirst(fullText.count))
                    fullText = newContent
                    tokenCount += 1
                    if tokenCount <= 3 || tokenCount % 20 == 0 {
                        print("[FM] Token \(tokenCount): +\"\(delta.prefix(40))\" (total \(fullText.count) chars)")
                    }
                    onToken(delta)
                }
            }
            print("[FM] Done: \(fullText.count) chars, \(tokenCount) tokens")
            return fullText
        } catch {
            print("[FM] Streaming error: \(error)")
            return nil
        }
    }

    /// Non-streaming fallback.
    func generateEntry(for pokemonName: String, useAdapter: Bool) async -> String? {
        guard let model = await getModel(useAdapter: useAdapter) else {
            return nil
        }

        let session = LanguageModelSession(model: model, instructions: instructions)

        do {
            let response = try await session.respond(to: "Tell me about \(pokemonName).")
            return response.content
        } catch {
            print("[FM] Generation error: \(error)")
            return nil
        }
    }
}
