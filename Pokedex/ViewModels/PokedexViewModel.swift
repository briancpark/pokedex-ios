import SwiftUI

@MainActor
final class PokedexViewModel: ObservableObject {
    // MARK: - Published State
    @Published var isClassifying = false
    @Published var lastResult: ClassificationResult?
    @Published var discoveredPokemon: Set<String> = []
    @Published var enabledGenerations: Set<Int> = Set(1...8)
    @Published var useAppleIntelligence = true
    @Published var useAdapter = true
    @Published var autoSpeak = true
    @Published var speechRate: Float = 0.5

    // MARK: - Services
    let ttsService = TTSService()
    private let classificationService = ClassificationService()
    private let llmService = PokedexLLMService()

    // MARK: - Persistence Keys
    private enum Keys {
        static let discovered = "discoveredPokemon"
        static let enabledGens = "enabledGenerations"
        static let useAI = "useAppleIntelligence"
        static let useAdapter = "useAdapter"
        static let autoSpeak = "autoSpeak"
        static let speechRate = "speechRate"
    }

    init() {
        loadSettings()
        classificationService.loadModels(enabledGens: enabledGenerations)
    }

    // MARK: - Classification

    func classify(image: UIImage) async {
        isClassifying = true
        defer { isClassifying = false }

        if let result = classificationService.classify(image: image) {
            lastResult = result
            discoveredPokemon.insert(result.pokemonName.lowercased())
            saveDiscovered()
        }
    }

    // MARK: - LLM Entry Generation

    /// Stream a Pokédex entry — calls onToken with each new chunk for live typing animation.
    /// Falls back to cached data if Apple Intelligence fails.
    func generatePokedexEntryStreaming(
        for pokemonName: String,
        onToken: @Sendable @escaping (String) -> Void
    ) async -> String {
        if useAppleIntelligence {
            let result = await llmService.generateEntryStreaming(
                for: pokemonName,
                useAdapter: useAdapter,
                onToken: { delta in
                    Task { @MainActor in
                        onToken(delta)
                    }
                }
            )
            if let entry = result {
                return entry
            }
            print("[FM] Falling back to cached Pokédex entry")
        }
        let entry = fallbackEntry(for: pokemonName)
        onToken(entry) // Show all at once for fallback
        return entry
    }

    private static var cachedFacts: [String: Any]? = {
        guard let url = Bundle.main.url(forResource: "pokemon_facts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let facts = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return facts
    }()

    private func fallbackEntry(for name: String) -> String {
        guard let pokemon = Self.cachedFacts?[name.lowercased()] as? [String: Any] else {
            return "\(name.capitalized), a Pokémon discovered in the wild!"
        }

        var lines: [String] = []

        // Header: name, dex number, genus
        let dex = pokemon["dex_num"] as? Int ?? 0
        let genus = pokemon["genus"] as? String ?? "Pokémon"
        lines.append("\(name.capitalized), number \(dex), the \(genus).")

        // Types
        if let types = pokemon["types"] as? [String] {
            let typeStr = types.map { $0.capitalized }.joined(separator: " and ")
            lines.append("Type: \(typeStr).")
        }

        // Flavor text (first available)
        if let flavors = pokemon["flavor_texts"] as? [String], let flavor = flavors.first {
            lines.append(flavor)
        }

        // Abilities
        if let abilities = pokemon["abilities"] as? [[String: Any]] {
            let names = abilities.map { ($0["name"] as? String ?? "").capitalized }
            lines.append("Abilities: \(names.joined(separator: ", ")).")
        }

        // Stats
        if let stats = pokemon["stats"] as? [String: Int] {
            let hp = stats["hp"] ?? 0
            let atk = stats["attack"] ?? 0
            let def = stats["defense"] ?? 0
            let spAtk = stats["sp_attack"] ?? 0
            let spDef = stats["sp_defense"] ?? 0
            let spd = stats["speed"] ?? 0
            lines.append("Base stats: HP \(hp), Attack \(atk), Defense \(def), Sp. Attack \(spAtk), Sp. Defense \(spDef), Speed \(spd).")
        }

        // Evolution
        if let chain = pokemon["evolution_chain"] as? [[String: String]], chain.count > 1 {
            let names = chain.map { ($0["name"] ?? "").capitalized }
            lines.append("Evolution: \(names.joined(separator: " → ")).")
        }

        return lines.joined(separator: "\n\n")
    }

    // MARK: - Settings Persistence

    func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(Array(enabledGenerations), forKey: Keys.enabledGens)
        defaults.set(useAppleIntelligence, forKey: Keys.useAI)
        defaults.set(useAdapter, forKey: Keys.useAdapter)
        defaults.set(autoSpeak, forKey: Keys.autoSpeak)
        defaults.set(speechRate, forKey: Keys.speechRate)

        // Reload models if generations changed
        classificationService.loadModels(enabledGens: enabledGenerations)
    }

    private func saveDiscovered() {
        UserDefaults.standard.set(Array(discoveredPokemon), forKey: Keys.discovered)
    }

    private func loadSettings() {
        let defaults = UserDefaults.standard

        if let discovered = defaults.stringArray(forKey: Keys.discovered) {
            self.discoveredPokemon = Set(discovered)
        }

        if let gens = defaults.array(forKey: Keys.enabledGens) as? [Int], !gens.isEmpty {
            self.enabledGenerations = Set(gens)
        }

        if defaults.object(forKey: Keys.useAI) != nil {
            self.useAppleIntelligence = defaults.bool(forKey: Keys.useAI)
        }
        if defaults.object(forKey: Keys.useAdapter) != nil {
            self.useAdapter = defaults.bool(forKey: Keys.useAdapter)
        }
        if defaults.object(forKey: Keys.autoSpeak) != nil {
            self.autoSpeak = defaults.bool(forKey: Keys.autoSpeak)
        }
        if defaults.object(forKey: Keys.speechRate) != nil {
            self.speechRate = defaults.float(forKey: Keys.speechRate)
        }

        ttsService.rate = speechRate
    }

    func resetDiscovered() {
        discoveredPokemon.removeAll()
        saveDiscovered()
    }
}
