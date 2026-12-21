import SwiftUI

/// Product image, name, brand and barcode.
struct ProductSummary: View {
    let product: Product
    /// Image to show instead of loading `product.imageURL`, for views that are rendered to an image.
    var preloadedImage: UIImage?

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ProductThumbnail(
                url: product.imageURL,
                preloadedImage: preloadedImage,
                size: Theme.Size.thumbnailLarge,
                backgroundColor: Theme.Palette.background
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(product.displayName)
                    .font(.title3.bold())
                    .foregroundStyle(Theme.Palette.navy)
                    .lineLimit(3)
                if let brand = product.brand {
                    Text(brand)
                        .font(.subheadline)
                        .foregroundStyle(Theme.Palette.secondaryText)
                }
                Text(product.barcode)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
            Spacer(minLength: 0)
        }
    }
}
