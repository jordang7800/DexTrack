import Foundation

struct FavoritePokemon: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let artwork: String?

    init(pokemon: Pokemon) {
        id = pokemon.id
        name = pokemon.name
        artwork = pokemon.imageURL?.absoluteString
    }

    var displayName: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
    var imageURL: URL? { artwork.flatMap { URL(string: $0) } }
}

// AppStorage persists the JSON string in the device's UserDefaults.
enum FavoriteStorage {
    static let key = "dextrack.favorites.v1"

    static func decode(_ json: String) -> [FavoritePokemon] {
        (try? JSONDecoder().decode([FavoritePokemon].self, from: Data(json.utf8))) ?? []
    }

    static func encode(_ favorites: [FavoritePokemon]) -> String? {
        guard let data = try? JSONEncoder().encode(favorites) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
