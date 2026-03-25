import AVFoundation

/// Text-to-speech service with streaming support.
/// Can speak sentence-by-sentence as tokens arrive from the LLM.
@MainActor
final class TTSService: NSObject, ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    var rate: Float = 0.5

    // Streaming state
    private var sentenceBuffer = ""
    private var isStreaming = false

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: .duckOthers)
            try session.setActive(true)
            print("[TTS] Audio session configured")
        } catch {
            print("[TTS] Audio session setup failed: \(error)")
        }
    }

    /// Start streaming mode — call feedToken() as tokens arrive, then finishStreaming().
    func startStreaming() {
        stop()
        sentenceBuffer = ""
        isStreaming = true
        isSpeaking = true
        try? AVAudioSession.sharedInstance().setActive(true)
        print("[TTS] Streaming started")
    }

    /// Feed a token chunk. Batches multiple sentences together to avoid
    /// overwhelming AVSpeechSynthesizer with tiny utterances.
    func feedToken(_ token: String) {
        guard isStreaming else { return }
        sentenceBuffer += token

        // Collect complete sentences
        var readyText = ""
        while let range = sentenceBuffer.rangeOfSentenceBoundary() {
            readyText += String(sentenceBuffer[sentenceBuffer.startIndex..<range.upperBound])
            sentenceBuffer = String(sentenceBuffer[range.upperBound...])
        }

        // Only speak when we have enough text (≥80 chars or ≥2 sentence endings)
        // This prevents rapid-fire short utterances that cause AVAudioBuffer errors.
        let sentenceCount = readyText.filter({ ".!?".contains($0) }).count
        if !readyText.isEmpty && (readyText.count >= 80 || sentenceCount >= 2 || !synthesizer.isSpeaking) {
            let text = readyText.trimmingCharacters(in: .whitespaces)
            if !text.isEmpty {
                speakUtterance(text)
            }
        } else {
            // Put it back — not enough to speak yet
            sentenceBuffer = readyText + sentenceBuffer
        }
    }

    /// Finish streaming — speak any remaining buffered text.
    func finishStreaming() {
        guard isStreaming else { return }
        isStreaming = false

        let remaining = sentenceBuffer.trimmingCharacters(in: .whitespaces)
        sentenceBuffer = ""
        if !remaining.isEmpty {
            speakUtterance(remaining)
        }
        print("[TTS] Streaming finished")
    }

    /// Speak a complete text (non-streaming).
    func speak(_ text: String) {
        stop()
        try? AVAudioSession.sharedInstance().setActive(true)
        isSpeaking = true
        speakUtterance(text)
    }

    func stop() {
        isStreaming = false
        sentenceBuffer = ""
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    /// Cached high-quality voice — resolved once at first use.
    private static let preferredVoice: AVSpeechSynthesisVoice? = {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        let enUS = allVoices.filter { $0.language == "en-US" }

        // Log available voices for debugging
        for v in enUS {
            print("[TTS] Voice: \(v.identifier) quality=\(v.quality.rawValue) name=\(v.name)")
        }

        // Prefer premium > enhanced > default
        if let premium = enUS.first(where: { $0.quality == .premium }) {
            print("[TTS] Selected premium voice: \(premium.name)")
            return premium
        }
        if let enhanced = enUS.first(where: { $0.quality == .enhanced }) {
            print("[TTS] Selected enhanced voice: \(enhanced.name)")
            return enhanced
        }
        if let any = enUS.first {
            print("[TTS] Selected voice: \(any.name)")
            return any
        }
        return nil
    }()

    private func speakUtterance(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.voice = Self.preferredVoice ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.preUtteranceDelay = 0
        utterance.postUtteranceDelay = 0.05
        print("[TTS] Queueing: \(text.prefix(50))...")
        synthesizer.speak(utterance)
    }
}

extension TTSService: @preconcurrency AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            if !self.synthesizer.isSpeaking && !isStreaming {
                isSpeaking = false
                print("[TTS] All done speaking")
            }
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            isSpeaking = false
        }
    }
}

private extension String {
    /// Find the first sentence boundary (. ! ? followed by space or end of string).
    func rangeOfSentenceBoundary() -> Range<String.Index>? {
        let terminators: [Character] = [".", "!", "?"]
        var i = startIndex
        while i < endIndex {
            let char = self[i]
            if terminators.contains(char) {
                let next = index(after: i)
                // End of string or followed by space/newline = sentence boundary
                if next == endIndex || self[next].isWhitespace || self[next].isNewline {
                    return startIndex..<next
                }
            }
            i = index(after: i)
        }
        return nil
    }
}
