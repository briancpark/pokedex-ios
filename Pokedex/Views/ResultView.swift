import SwiftUI

struct ResultView: View {
    let result: ClassificationResult
    @ObservedObject var viewModel: PokedexViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var stableText = ""      // Already visible, fully opaque
    @State private var newChunk = ""        // Latest token, fading in
    @State private var newChunkOpacity: Double = 0
    @State private var isGenerating = false
    @State private var isSpeaking = false
    @State private var isComplete = false

    private var displayedText: String { stableText + newChunk }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Captured image
                    Image(uiImage: result.image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 8)
                        .padding(.horizontal)

                    // Pokemon name + confidence
                    VStack(spacing: 6) {
                        Text(result.pokemonName.capitalized)
                            .font(.largeTitle.bold())

                        HStack(spacing: 12) {
                            Label("Gen \(result.generation)", systemImage: "globe")
                            Label(
                                String(format: "%.1f%%", result.confidence * 100),
                                systemImage: "checkmark.circle"
                            )
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Divider()
                        .padding(.horizontal)

                    // Pokedex entry — only NEW text fades in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Pokédex Entry", systemImage: "book.closed")
                                .font(.headline)
                            Spacer()

                            if isComplete {
                                Button {
                                    toggleSpeech(displayedText)
                                } label: {
                                    Image(systemName: isSpeaking ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                        .font(.title3)
                                        .foregroundStyle(.red)
                                }
                            }
                        }

                        if stableText.isEmpty && newChunk.isEmpty && isGenerating {
                            HStack(spacing: 8) {
                                ProgressView()
                                Text("Consulting the Pokédex...")
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        } else if !displayedText.isEmpty {
                            // Stable text (full opacity) + new chunk (fading in)
                            (Text(stableText) +
                             Text(newChunk).foregroundColor(.primary.opacity(newChunkOpacity)))
                                .font(.body)
                                .lineSpacing(4)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 20)
                }
                .padding(.top)
            }
            .navigationTitle("Identified!")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        viewModel.ttsService.stop()
                        dismiss()
                    }
                }
            }
        }
        .task {
            await generateEntry()
        }
        .onDisappear {
            viewModel.ttsService.stop()
        }
    }

    private func generateEntry() async {
        isGenerating = true

        if viewModel.autoSpeak {
            viewModel.ttsService.startStreaming()
            isSpeaking = true
        }

        let finalText = await viewModel.generatePokedexEntryStreaming(
            for: result.pokemonName,
            onToken: { delta in
                // Move previous new chunk into stable text
                stableText += newChunk

                // Set new chunk with fade-in
                newChunkOpacity = 0
                newChunk = delta
                withAnimation(.easeIn(duration: 0.25)) {
                    newChunkOpacity = 1.0
                }

                if viewModel.autoSpeak {
                    viewModel.ttsService.feedToken(delta)
                }
            }
        )

        // Finalize
        stableText = finalText
        newChunk = ""
        newChunkOpacity = 1.0
        isGenerating = false
        isComplete = true

        if viewModel.autoSpeak {
            viewModel.ttsService.finishStreaming()
        }
    }

    private func toggleSpeech(_ text: String) {
        if isSpeaking {
            viewModel.ttsService.stop()
            isSpeaking = false
        } else {
            viewModel.ttsService.speak(text)
            isSpeaking = true
        }
    }
}
