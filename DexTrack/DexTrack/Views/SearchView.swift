import SwiftUI

struct SearchView: View {
    @State private var query = ""
    @State private var result: Pokemon?
    @State private var loading = false
    @State private var error: String?
    private let service = PokemonService()
    private var normalized: String { query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: " ", with: "-") }

    var body: some View {
        NavigationStack {
            List {
                Section("Find a Pokemon") {
                    TextField("Name or Pokedex number", text: $query)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.search).onSubmit { Task { await search() } }
                    Button { Task { await search() } } label: { Label("Search", systemImage: "magnifyingglass") }
                        .disabled(normalized.isEmpty || loading)
                }
                if loading { ProgressView("Searching...") }
                if let error { Text(error).foregroundStyle(.secondary) }
                if let result {
                    Section("Result") {
                        NavigationLink { PokemonDetailView(name: result.name, initialPokemon: result) } label: {
                            HStack(spacing: 14) {
                                PokemonArtwork(url: result.imageURL).frame(width: 70, height: 70)
                                VStack(alignment: .leading) {
                                    Text(result.displayName).font(.headline)
                                    Text("Pokedex #\(result.id)").foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } else if !loading && error == nil { Text("Try pikachu, charizard, or 150.").foregroundStyle(.secondary) }
            }.navigationTitle("Search")
        }
    }

    private func search() async {
        let name = normalized
        guard !name.isEmpty, !loading else { return }
        loading = true; error = nil; result = nil
        defer { loading = false }
        do { result = try await service.fetchPokemon(named: name) }
        catch is CancellationError { }
        catch { if !Task.isCancelled { self.error = error.localizedDescription } }
    }
}
