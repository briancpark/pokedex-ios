import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: PokedexViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Vision Transformer") {
                    ForEach(PokemonGeneration.allCases) { gen in
                        Toggle(isOn: Binding(
                            get: { viewModel.enabledGenerations.contains(gen.number) },
                            set: { enabled in
                                if enabled {
                                    viewModel.enabledGenerations.insert(gen.number)
                                } else {
                                    viewModel.enabledGenerations.remove(gen.number)
                                }
                                viewModel.saveSettings()
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Gen \(gen.number) — \(gen.regionName)")
                                    .font(.body)
                                Text("\(gen.species.count) species")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Pokédex Entry") {
                    Toggle("Use Apple Intelligence", isOn: $viewModel.useAppleIntelligence)
                        .onChange(of: viewModel.useAppleIntelligence) {
                            viewModel.saveSettings()
                        }

                    if viewModel.useAppleIntelligence {
                        Toggle("Use Trained Adapter", isOn: $viewModel.useAdapter)
                            .onChange(of: viewModel.useAdapter) {
                                viewModel.saveSettings()
                            }
                        Text("Uses on-device Apple Foundation Model to generate Pokédex entries. The trained adapter provides more accurate Pokémon facts.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Uses cached Pokédex data from PokéAPI (no LLM required).")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Text-to-Speech") {
                    Toggle("Auto-Speak Entries", isOn: $viewModel.autoSpeak)
                        .onChange(of: viewModel.autoSpeak) {
                            viewModel.saveSettings()
                        }

                    Picker("Voice Speed", selection: $viewModel.speechRate) {
                        Text("Slow").tag(Float(0.4))
                        Text("Normal").tag(Float(0.5))
                        Text("Fast").tag(Float(0.6))
                    }
                    .onChange(of: viewModel.speechRate) {
                        viewModel.saveSettings()
                    }
                }

                Section("Data") {
                    Button("Reset Discovered Pokémon") {
                        viewModel.resetDiscovered()
                    }
                    .foregroundStyle(.red)

                    HStack {
                        Text("Discovered")
                        Spacer()
                        Text("\(viewModel.discoveredPokemon.count) Pokémon")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Model")
                        Spacer()
                        Text("ViT-Base/16 + LoRA")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
