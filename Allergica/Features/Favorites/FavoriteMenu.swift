import SwiftUI

/// Long-press menu of a product card: adds the product to the favorites or removes it.
/// Without product data there is nothing to add, so the card gets no menu.
private struct FavoriteMenu: ViewModifier {
    let product: Product?

    @Environment(FavoritesStore.self) private var favorites

    func body(content: Content) -> some View {
        content
            // The lifted preview is the card itself, not the full row with its margins.
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: Theme.Radius.card))
            .contextMenu {
                if let product {
                    let isFavorite = favorites.isFavorite(barcode: product.barcode)
                    Button {
                        favorites.toggle(product)
                    } label: {
                        Label(
                            isFavorite ? "Remove from favorites" : "Add to favorites",
                            systemImage: isFavorite ? "heart.slash" : "heart"
                        )
                    }
                }
            }
    }
}

extension View {
    func favoriteMenu(for product: Product?) -> some View {
        modifier(FavoriteMenu(product: product))
    }
}
