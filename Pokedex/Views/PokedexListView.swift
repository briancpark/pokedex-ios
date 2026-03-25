import SwiftUI

struct PokedexListView: View {
    @ObservedObject var viewModel: PokedexViewModel

    var body: some View {
        NavigationStack {
            List {
                ForEach(PokemonGeneration.allCases) { gen in
                    Section {
                        ForEach(gen.species, id: \.self) { name in
                            PokemonRow(
                                name: name,
                                discovered: viewModel.discoveredPokemon.contains(name.lowercased())
                            )
                        }
                    } header: {
                        GenSectionHeader(gen: gen, discoveredPokemon: viewModel.discoveredPokemon)
                    }
                }
            }
            .navigationTitle("Pokédex")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(viewModel.discoveredPokemon.count) discovered")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

private struct PokemonRow: View {
    let name: String
    let discovered: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: discovered ? "circle.fill" : "circle")
                .font(.caption)
                .foregroundStyle(discovered ? Color.red : Color.gray.opacity(0.3))

            Text(discovered ? name.capitalized : "???")
                .font(.body.monospaced())
                .foregroundStyle(discovered ? Color.primary : Color.gray.opacity(0.3))

            Spacer()

            if discovered {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                    .font(.caption)
            }
        }
    }
}

private struct GenSectionHeader: View {
    let gen: PokemonGeneration
    let discoveredPokemon: Set<String>

    var body: some View {
        let count = gen.species.filter { discoveredPokemon.contains($0.lowercased()) }.count
        HStack {
            Text("Gen \(gen.number) — \(gen.regionName)")
                .font(.headline)
            Spacer()
            Text("\(count)/\(gen.species.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
