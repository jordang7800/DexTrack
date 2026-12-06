import SwiftUI

struct FavoritesView: View {
    @AppStorage(FavoriteStorage.key) private var savedJSON = "[]"
    private var favorites: [FavoritePokemon] { FavoriteStorage.decode(savedJSON) }

    var body: some View {
        NavigationStack {
            Group {
                if favorites.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "heart").font(.system(size: 48)).foregroundStyle(.secondary)
                        Text("No favorites yet").font(.title2.bold())
                        Text("Open a Pokemon from Home, Browse or Search and tap the heart to save it.")
                            .foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }.padding()
                } else {
                    List {
                        Section("Saved Pokemon · \(favorites.count)") {
                            ForEach(favorites) { favorite in
                                NavigationLink { PokemonDetailView(name: favorite.name) } label: {
                                    HStack(spacing: 14) {
                                        PokemonArtwork(url: favorite.imageURL).frame(width: 64, height: 64)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(favorite.displayName).font(.headline)
                                            Text(String(format: "#%03d", favorite.id)).font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "heart.fill").foregroundStyle(.red).accessibilityHidden(true)
                                    }.padding(.vertical, 4)
                                }
                            }.onDelete(perform: remove)
                        }
                        Section {
                            Label("Saved on this device", systemImage: "checkmark.circle").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Favorites")
            .toolbar { if !favorites.isEmpty { EditButton() } }
        }
    }

    private func remove(at offsets: IndexSet) {
        var updated = favorites
        updated.remove(atOffsets: offsets)
        if let json = FavoriteStorage.encode(updated) { withAnimation { savedJSON = json } }
    }
}
