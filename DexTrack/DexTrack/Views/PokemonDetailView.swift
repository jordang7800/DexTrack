import SwiftUI

struct PokemonDetailView: View {
    let name: String
    @AppStorage(FavoriteStorage.key) private var savedJSON = "[]"
    @State private var pokemon: Pokemon?
    @State private var loading = false
    @State private var error: String?
    private let service = PokemonService()

    init(name: String, initialPokemon: Pokemon? = nil) {
        self.name = name
        _pokemon = State(initialValue: initialPokemon)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let pokemon {
                    VStack(spacing: 10) {
                        PokemonArtwork(url: pokemon.imageURL).frame(height: 220)
                        Text(String(format: "#%03d", pokemon.id)).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                        Text(pokemon.displayName).font(.largeTitle.bold())
                        HStack {
                            ForEach(pokemon.types, id: \.type.name) { entry in
                                Text(entry.type.displayName).font(.subheadline.bold()).padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(.quaternary, in: Capsule())
                            }
                        }
                    }.frame(maxWidth: .infinity)
                    Button {
                        toggleFavorite(pokemon)
                    } label: {
                        Label(isFavorite(pokemon) ? "Remove from favorites" : "Save to favorites",
                              systemImage: isFavorite(pokemon) ? "heart.fill" : "heart")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isFavorite(pokemon) ? .red : .accentColor)
                    GroupBox("Measurements") {
                        VStack(spacing: 10) {
                            LabeledContent("Height", value: String(format: "%.1f m", Double(pokemon.height) / 10))
                            LabeledContent("Weight", value: String(format: "%.1f kg", Double(pokemon.weight) / 10))
                        }.padding(.top, 5)
                    }
                    GroupBox("Abilities") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(pokemon.abilities, id: \.ability.name) { entry in Text(entry.ability.displayName) }
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 5)
                    }
                    GroupBox("Base stats") {
                        VStack(spacing: 10) {
                            ForEach(pokemon.stats) { stat in LabeledContent(stat.stat.displayName, value: String(stat.baseStat)) }
                        }.padding(.top, 5)
                    }
                    RequestInfo(endpoint: service.pokemonURL(named: pokemon.name).absoluteString)
                } else if let error {
                    Text(error).foregroundStyle(.secondary)
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent)
                } else { ProgressView("Loading Pokemon...").frame(maxWidth: .infinity) }
            }.padding()
        }
        .navigationTitle(pokemon?.displayName ?? name.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .task { if pokemon == nil { await load() } }
    }

    private func isFavorite(_ pokemon: Pokemon) -> Bool {
        FavoriteStorage.decode(savedJSON).contains { $0.id == pokemon.id }
    }

    private func toggleFavorite(_ pokemon: Pokemon) {
        var favorites = FavoriteStorage.decode(savedJSON)
        if favorites.contains(where: { $0.id == pokemon.id }) {
            favorites.removeAll { $0.id == pokemon.id }
        } else {
            favorites.append(FavoritePokemon(pokemon: pokemon))
        }
        if let json = FavoriteStorage.encode(favorites) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { savedJSON = json }
        }
    }

    private func load() async {
        guard !loading else { return }
        loading = true; error = nil
        defer { loading = false }
        do { pokemon = try await service.fetchPokemon(named: name) }
        catch is CancellationError { }
        catch { if !Task.isCancelled { self.error = error.localizedDescription } }
    }
}
