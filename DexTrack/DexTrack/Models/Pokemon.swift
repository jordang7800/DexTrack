import Foundation

struct NamedAPIResource: Codable, Hashable, Identifiable {
    let name: String
    let url: String?
    var id: String { name }
    var displayName: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
    var pokemonID: Int? { url.flatMap { URL(string: $0)?.pathComponents.last }.flatMap(Int.init) }
    var artworkURL: URL? {
        guard let pokemonID else { return nil }
        return URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(pokemonID).png")
    }
}

struct PokemonPage: Codable {
    let count: Int
    let next: String?
    let results: [NamedAPIResource]
}

struct Pokemon: Codable, Identifiable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let abilities: [PokemonAbility]
    let types: [PokemonTypeEntry]
    let sprites: PokemonSprites
    let stats: [PokemonStat]

    var displayName: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
    var imageURL: URL? {
        (sprites.other?.officialArtwork?.frontDefault ?? sprites.frontDefault).flatMap { URL(string: $0) }
    }
}

struct PokemonAbility: Codable {
    let ability: NamedAPIResource
}

struct PokemonTypeEntry: Codable {
    let type: NamedAPIResource
}

struct PokemonStat: Codable, Identifiable {
    let baseStat: Int
    let stat: NamedAPIResource
    var id: String { stat.name }
    enum CodingKeys: String, CodingKey { case baseStat = "base_stat", stat }
}

struct PokemonSprites: Codable {
    let frontDefault: String?
    let other: OtherSprites?
    enum CodingKeys: String, CodingKey { case frontDefault = "front_default", other }
}

struct OtherSprites: Codable {
    let officialArtwork: Artwork?
    enum CodingKeys: String, CodingKey { case officialArtwork = "official-artwork" }
}

struct Artwork: Codable {
    let frontDefault: String?
    enum CodingKeys: String, CodingKey { case frontDefault = "front_default" }
}
