import Foundation

final class PokemonService {
    private let baseURL = URL(string: "https://pokeapi.co/api/v2/")!

    func pokemonURL(named name: String) -> URL {
        baseURL.appendingPathComponent("pokemon").appendingPathComponent(name.lowercased()).appendingPathComponent("")
    }

    func fetchPokemon(named name: String) async throws -> Pokemon {
        try await request(pokemonURL(named: name))
    }

    func fetchPage(offset: Int = 0, limit: Int = 30) async throws -> PokemonPage {
        var components = URLComponents(url: baseURL.appendingPathComponent("pokemon/"), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "limit", value: String(limit)), URLQueryItem(name: "offset", value: String(offset))]
        guard let url = components.url else { throw URLError(.badURL) }
        return try await request(url)
    }

    private func request<T: Decodable>(_ url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200...299).contains(response.statusCode) else { throw PokemonAPIError.http(response.statusCode) }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum PokemonAPIError: LocalizedError {
    case http(Int)
    var errorDescription: String? {
        switch self {
        case .http(404): return "Pokemon not found. Try its exact name or Pokedex number."
        case .http(let code): return "The API returned HTTP \(code). Please try again."
        }
    }
}
