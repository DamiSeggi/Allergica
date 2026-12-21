import SwiftUI

/// Heart button that adds a product to the favorites or removes it.
struct FavoriteButton: View {
    let product: Product

    @Environment(FavoritesStore.self) private var favorites
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isFavorite: Bool { favorites.isFavorite(barcode: product.barcode) }

    var body: some View {
        Button {
            favorites.toggle(product)
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.title3)
                .foregroundStyle(isFavorite ? Theme.Palette.accent : Theme.Palette.secondaryText)
                .contentTransition(.symbolEffect(.replace))
                .frame(minWidth: Theme.Size.minimumTapTarget, minHeight: Theme.Size.minimumTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(Theme.Motion.resolved(Theme.Motion.selection, reduceMotion: reduceMotion), value: isFavorite)
        .sensoryFeedback(.selection, trigger: isFavorite)
        .accessibilityLabel("Favorite")
        .accessibilityAddTraits(.isToggle)
        .accessibilityAddTraits(isFavorite ? .isSelected : [])
    }
}
