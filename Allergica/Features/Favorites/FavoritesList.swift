import SwiftUI

/// The favorites as cards. A tap opens the product; swiping removes it from the favorites.
struct FavoritesList: View {
    let favorites: [FavoriteProduct]
    let ratings: RatingCache
    let onOpen: (FavoriteProduct) -> Void

    @Environment(FavoritesStore.self) private var store
    @Environment(AllergyStore.self) private var allergies
    @Environment(NetworkMonitor.self) private var network
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var openRowID: String?

    var body: some View {
        List {
            ForEach(favorites) { favorite in
                SwipeToDeleteRow(
                    id: favorite.id,
                    openRowID: $openRowID,
                    isEnabled: network.isOnline,
                    actionName: "Remove from favorites"
                ) {
                    withAnimation(Theme.Motion.resolved(Theme.Motion.standard, reduceMotion: reduceMotion)) {
                        store.toggle(favorite.product)
                    }
                } content: {
                    Button {
                        handleTap(on: favorite)
                    } label: {
                        ProductRow(
                            name: favorite.productName,
                            subtitle: favorite.brand,
                            imageURL: favorite.imageURL,
                            status: ratings.status(of: favorite.product, selectedKeys: allergies.selectedKeys),
                            isFavorite: false
                        )
                    }
                    .buttonStyle(.plain)
                    .productMenu(for: favorite.product)
                    .padding(.horizontal, Theme.Spacing.md)
                }
                .cardListRow()
            }
        }
        .cardList()
        .onScrollPhaseChange { _, phase in
            if phase == .interacting {
                openRowID = nil
            }
        }
    }

    /// A tap closes a revealed delete button first; otherwise it opens the product.
    private func handleTap(on favorite: FavoriteProduct) {
        if openRowID != nil {
            openRowID = nil
        } else {
            onOpen(favorite)
        }
    }
}
