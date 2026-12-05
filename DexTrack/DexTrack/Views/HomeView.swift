import SwiftUI

struct HomeView: View {
    @State private var pokemon: Pokemon?
    @State private var loading = false
    @State private var error: String?
    private let service = PokemonService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your Pokemon companion").font(.title2.bold())
                        Text("Explore the Pokedex, discover abilities and compare base stats.").foregroundStyle(.secondary)
                    }
                    Text("Featured Pokemon").font(.headline)
                    if let pokemon {
                        NavigationLink {
                            PokemonDetailView(name: pokemon.name, initialPokemon: pokemon)
                        } label: {
                            VStack(spacing: 12) {
                                PokemonArtwork(url: pokemon.imageURL).frame(height: 190)
                                Text(pokemon.displayName).font(.title.bold())
                                Text(pokemon.types.map { $0.type.displayName }.joined(separator: " · ")).foregroundStyle(.secondary)
                                Label("View details", systemImage: "arrow.right.circle")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 20))
                        }.buttonStyle(.plain)
                    } else if loading { ProgressView("Loading featured Pokemon...") }
                    if let error { Text(error).foregroundStyle(.secondary) }
                    Button { Task { await load(String(Int.random(in: 1...151))) } } label: {
                        Label("Discover another Pokemon", systemImage: "shuffle").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent).disabled(loading)
                }.padding()
            }
            .navigationTitle("DexTrack")
            .task { if pokemon == nil { await load("pikachu") } }
        }
    }

    private func load(_ name: String) async {
        guard !loading else { return }
        loading = true; error = nil
        defer { loading = false }
        do { pokemon = try await service.fetchPokemon(named: name) }
        catch is CancellationError { }
        catch { if !Task.isCancelled { self.error = error.localizedDescription } }
    }
}
