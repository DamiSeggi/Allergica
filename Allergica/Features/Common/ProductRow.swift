import SwiftUI

/// One product as a card in the history and favorites lists: image, name, details and rating.
/// At accessibility text sizes its parts stack vertically.
struct ProductRow: View {
    let name: String?
    let subtitle: String?
    let imageURL: URL?
    let status: CompatibilityStatus
    let isFavorite: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isStacked: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))

        layout {
            ProductThumbnail(
                url: imageURL,
                size: Theme.Size.thumbnailSmall,
                backgroundColor: Theme.Palette.background
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.compact) {
                    Text(name ?? String(localized: Product.unknownName))
                        .font(.headline)
                        .foregroundStyle(Theme.Palette.navy)
                        .lineLimit(isStacked ? nil : 2)
                    if isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(Theme.Palette.accent)
                            .accessibilityHidden(true)
                    }
                }
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Theme.Palette.secondaryText)
                        .lineLimit(isStacked ? nil : 2)
                }
            }

            if !isStacked {
                Spacer(minLength: Theme.Spacing.sm)
            }

            StatusMark(status: status)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .contentShape(Rectangle())
        .accessibilityValue(isFavorite ? "Favorite" : "")
    }
}

/// Status symbol with its title in the color of the rating: below the symbol, or beside it at accessibility text sizes.
private struct StatusMark: View {
    private static let minimumWidth: CGFloat = 56

    let status: CompatibilityStatus

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isInline: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        let layout = isInline
            ? AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(VStackLayout(spacing: Theme.Spacing.xxs))

        layout {
            Image(systemName: status.symbol)
                .font(.title2)
                .accessibilityHidden(true)
            Text(status.title)
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(status.color)
        .frame(minWidth: isInline ? nil : Self.minimumWidth)
        .accessibilityElement(children: .combine)
    }
}
