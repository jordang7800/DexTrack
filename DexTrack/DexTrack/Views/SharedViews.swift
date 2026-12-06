import SwiftUI

struct PokemonArtwork: View {
    let url: URL?
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image): image.resizable().scaledToFit()
            case .empty:
                if url != nil { ProgressView() } else { placeholder }
            case .failure: placeholder
            @unknown default: placeholder
            }
        }
        .accessibilityHidden(true)
    }
    private var placeholder: some View {
        Image(systemName: "photo").font(.title2).foregroundStyle(.secondary)
    }
}

struct PokemonRow: View {
    let resource: NamedAPIResource
    var body: some View {
        HStack(spacing: 14) {
            PokemonArtwork(url: resource.artworkURL)
                .frame(width: 64, height: 64)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(resource.displayName).font(.headline)
                if let id = resource.pokemonID { Text(String(format: "#%03d", id)).font(.caption).foregroundStyle(.secondary) }
            }
        }
        .padding(.vertical, 4)
    }
}

struct RequestInfo: View {
    let endpoint: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("GET · Successful response").font(.caption.bold()).foregroundStyle(.green)
            Text(endpoint).font(.caption2.monospaced()).textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}
