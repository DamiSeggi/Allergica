import SwiftUI

/// Long-press menu of a product card: shares the product or adds it to the favorites or removes it.
/// Without product data there is nothing to share or add, and without a connection nothing can be changed,
/// so the card gets no menu.
private struct ProductMenu: ViewModifier {
    let product: Product?

    @Environment(FavoritesStore.self) private var favorites
    @Environment(AllergyStore.self) private var allergies
    @Environment(NetworkMonitor.self) private var network

    func body(content: Content) -> some View {
        content
            // The lifted preview is the card itself, not the full row with its margins.
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: Theme.Radius.card))
            .contextMenu {
                if let product, network.isOnline {
                    ProductShareLink(product: product, result: result(for: product)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    favoriteButton(for: product)
                }
            }
    }

    private func favoriteButton(for product: Product) -> some View {
        let isFavorite = favorites.isFavorite(barcode: product.barcode)
        return Button {
            favorites.toggle(product)
        } label: {
            Label(
                isFavorite ? "Remove from favorites" : "Add to favorites",
                systemImage: isFavorite ? "heart.slash" : "heart"
            )
        }
    }

    private func result(for product: Product) -> CompatibilityResult {
        CompatibilityChecker().evaluate(product, selectedKeys: allergies.selectedKeys)
    }
}

extension View {
    func productMenu(for product: Product?) -> some View {
        modifier(ProductMenu(product: product))
    }
}
