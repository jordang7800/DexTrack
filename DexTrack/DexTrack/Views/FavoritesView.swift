import SwiftUI

struct FavoritesView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Image(systemName: "heart").font(.system(size: 48)).foregroundStyle(.secondary)
                Text("Your collection").font(.title2.bold())
                Text("Saving favorites will be added in the next milestone.").foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.padding().navigationTitle("Favorites")
        }
    }
}
