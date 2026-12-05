import SwiftUI

struct BrowseView: View {
    @State private var items: [NamedAPIResource] = []
    @State private var hasMore = true
    @State private var loading = false
    @State private var error: String?
    private let service = PokemonService()
    private let pageSize = 30

    var body: some View {
        NavigationStack {
            List {
                if !items.isEmpty {
                    Section { RequestInfo(endpoint: "https://pokeapi.co/api/v2/pokemon/?limit=30&offset=0") }
                }
                Section("Pokemon · \(items.count) loaded") {
                    ForEach(items) { item in
                        NavigationLink { PokemonDetailView(name: item.name) } label: { PokemonRow(resource: item) }
                    }
                    if loading { ProgressView("Loading Pokemon...") }
                    if let error { Text(error).foregroundStyle(.secondary) }
                    if hasMore && !loading {
                        Button(items.isEmpty ? "Load Pokemon" : "Load more Pokemon") { Task { await loadPage() } }
                    }
                }
            }
            .navigationTitle("Browse")
            .task { if items.isEmpty { await loadPage() } }
        }
    }

    private func loadPage() async {
        guard !loading, hasMore else { return }
        loading = true; error = nil
        defer { loading = false }
        do {
            let page = try await service.fetchPage(offset: items.count, limit: pageSize)
            items.append(contentsOf: page.results)
            hasMore = page.next != nil && !page.results.isEmpty
        } catch is CancellationError { }
        catch { if !Task.isCancelled { self.error = error.localizedDescription } }
    }
}
