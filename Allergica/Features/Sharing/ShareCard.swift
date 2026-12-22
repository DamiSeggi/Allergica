import SwiftUI
import UIKit

/// The branded card that is shared as an image: logo, rating, product, reasons and a packaging reminder.
/// It always uses the light appearance and a fixed text size, so it looks the same for every recipient.
struct ShareCard: View {
    static let width: CGFloat = 360

    let product: Product
    let result: CompatibilityResult
    let productImage: UIImage?
    let date: Date

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            header
            status
            ProductSummary(product: product, preloadedImage: productImage)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            if !result.reasons.isEmpty {
                ReasonList(reasons: result.reasons)
            }
            footer
        }
        .padding(Theme.Spacing.lg)
        .frame(width: Self.width)
        .background(Theme.Palette.background)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            BrandMark(size: Theme.Size.shareLogo)
            Text(verbatim: "Allergica")
                .font(.title3.bold())
                .foregroundStyle(Theme.Palette.navy)
            Spacer(minLength: Theme.Spacing.sm)
            Text(date, format: .dateTime.day().month(.abbreviated).year())
                .font(.footnote)
                .foregroundStyle(Theme.Palette.secondaryText)
        }
    }

    private var status: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: result.status.symbol)
                .font(.system(size: Theme.Size.heroIcon, weight: .semibold))
                .foregroundStyle(result.status.color)
            Text(result.status.title)
                .font(.title.bold())
                .foregroundStyle(Theme.Palette.navy)
            Text(Disclaimer.senderOnlyNotice)
                .font(.footnote)
                .foregroundStyle(Theme.Palette.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .tinted(result.status.color, cornerRadius: Theme.Radius.card)
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let url = product.openFoodFactsPageURL {
                Text(verbatim: url.absoluteString)
                    .font(.caption2)
                    .foregroundStyle(Theme.Palette.accent)
            }
            Text(Disclaimer.packagingNotice)
                .font(.footnote)
        }
        .foregroundStyle(Theme.Palette.secondaryText)
        .multilineTextAlignment(.center)
    }
}

#Preview {
    ShareCard(
        product: Product(
            barcode: "3017620422003", name: "Nutella", brand: "Ferrero", imageURL: nil,
            ingredientsText: nil, allergenTags: ["en:milk"], traceTags: [], isIngredientsListComplete: true
        ),
        result: CompatibilityResult(status: .notOK, reasons: [.contains(allergenKey: "milk")]),
        productImage: nil,
        date: Date()
    )
}
