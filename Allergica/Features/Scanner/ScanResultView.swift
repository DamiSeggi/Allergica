import SwiftUI

/// Result of a scan: traffic-light status, product details and the reasons behind the rating.
struct ScanResultView: View {
    let outcome: ScanOutcome
    let onRetry: () -> Void
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At accessibility text sizes a pinned footer would leave little room for the result.
    private var isDisclaimerInline: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                StatusBanner(status: outcome.status, headline: headline, detail: detail)

                if case let .found(product, result) = outcome {
                    ProductHeader(product: product)
                    if !result.reasons.isEmpty {
                        ReasonList(reasons: result.reasons)
                    }
                    if let ingredients = product.ingredientsText {
                        IngredientsCard(text: ingredients)
                    }
                }

                if isDisclaimerInline {
                    disclaimer
                }
            }
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.Palette.background)
        .safeAreaInset(edge: .bottom) { actions }
        .presentationDragIndicator(.visible)
        .favoritesErrorAlert()
    }

    // MARK: - Texts

    private var headline: String {
        switch outcome {
        case let .found(_, result):
            String(localized: result.status.title)
        case .notFound: String(localized: "Product not found")
        case .lookupFailed: String(localized: "Couldn't check")
        }
    }

    private var detail: String {
        switch outcome {
        case let .found(_, result):
            switch result.status {
            case .ok:
                String(localized: "No selected allergens were found in the available product data.")
            case .notOK:
                String(localized: "This product contains \(allergenNames(in: result)). Do not eat it.")
            case .uncertain:
                String(localized: "We can't be sure this product is safe for you. Please check the packaging.")
            }
        case .notFound:
            String(localized: "We couldn't find this barcode. Please check the ingredients on the packaging.")
        case let .lookupFailed(_, error):
            message(for: error) + " " + String(localized: "Please check the ingredients on the packaging.")
        }
    }

    private func allergenNames(in result: CompatibilityResult) -> String {
        let keys = result.reasons.compactMap { reason -> String? in
            if case let .contains(key) = reason { key } else { nil }
        }
        return keys.map { AllergenCatalog.inlineName(forKey: $0) }
            .formatted(.list(type: .and))
    }

    private func message(for error: ProductLookupError) -> String {
        switch error {
        case .offline: String(localized: "You seem to be offline.")
        case .timedOut: String(localized: "The product database took too long to respond.")
        case .rateLimited: String(localized: "Too many requests right now.")
        case .serverError: String(localized: "The product database is currently unavailable.")
        case .invalidBarcode: String(localized: "This isn't a valid product barcode.")
        case .invalidResponse: String(localized: "The product data couldn't be read.")
        }
    }

    // MARK: - Actions

    private var actions: some View {
        VStack(spacing: Theme.Spacing.md) {
            if !isDisclaimerInline {
                disclaimer
            }

            VStack(spacing: Theme.Spacing.sm) {
                if case .lookupFailed = outcome {
                    Button("Try again", action: onRetry)
                        .buttonStyle(PrimaryButtonStyle())
                    Button("Scan another product", action: onDone)
                        .buttonStyle(SecondaryButtonStyle())
                } else {
                    Button("Scan another product", action: onDone)
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Palette.background)
    }

    private var disclaimer: some View {
        Text("Always check the product packaging. Allergica does not provide medical advice.")
            .font(.footnote)
            .foregroundStyle(Theme.Palette.secondaryText)
            .multilineTextAlignment(.center)
    }
}

// MARK: - Subviews

/// Status card at the top of the result: large symbol, headline and explanation.
private struct StatusBanner: View {
    let status: CompatibilityStatus
    let headline: String
    let detail: String
    @ScaledMetric(relativeTo: .largeTitle) private var iconSize = Theme.Size.heroIcon

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: status.symbol)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(status.color)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.sm) {
                Text(headline)
                    .font(.title.bold())
                    .foregroundStyle(Theme.Palette.navy)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .tinted(status.color, cornerRadius: Theme.Radius.card)
        .accessibilityElement(children: .combine)
    }
}

/// Product image, name, brand and barcode.
private struct ProductHeader: View {
    let product: Product

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.md) {
                ProductThumbnail(
                    url: product.imageURL,
                    size: Theme.Size.thumbnailLarge,
                    backgroundColor: Theme.Palette.background
                )

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(product.name ?? String(localized: "Unknown product"))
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
            .accessibilityElement(children: .combine)

            FavoriteButton(product: product)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// The reasons behind the rating, one tinted row per reason.
private struct ReasonList: View {
    let reasons: [CompatibilityResult.Reason]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Details")
                .font(.headline)
                .foregroundStyle(Theme.Palette.navy)
            ForEach(Array(reasons.enumerated()), id: \.offset) { _, reason in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: symbol(for: reason))
                        .foregroundStyle(color(for: reason))
                    Text(text(for: reason))
                        .font(.subheadline)
                        .foregroundStyle(Theme.Palette.navy)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .tinted(color(for: reason), cornerRadius: Theme.Radius.small)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func color(for reason: CompatibilityResult.Reason) -> Color {
        if case .contains = reason { Theme.Palette.statusNotOK } else { Theme.Palette.statusUncertain }
    }

    private func text(for reason: CompatibilityResult.Reason) -> String {
        switch reason {
        case let .contains(key):
            String(localized: "Contains \(AllergenCatalog.inlineName(forKey: key))")
        case let .mayContain(key):
            String(localized: "May contain traces of \(AllergenCatalog.inlineName(forKey: key))")
        case let .unspecifiedType(key):
            String(localized: "Contains \(AllergenCatalog.inlineName(forKey: key)), but the type isn't specified")
        case .incompleteProductData:
            String(localized: "Ingredient or allergen data is incomplete")
        case .unrecognizedAllergenInfo:
            String(localized: "Some allergen information couldn't be interpreted")
        }
    }

    private func symbol(for reason: CompatibilityResult.Reason) -> String {
        switch reason {
        case .contains: "xmark.circle.fill"
        case .mayContain, .unspecifiedType, .incompleteProductData, .unrecognizedAllergenInfo:
            "exclamationmark.circle.fill"
        }
    }
}

/// The ingredients as a collapsible list.
private struct IngredientsCard: View {
    let text: String
    @State private var isExpanded = false

    private var items: [String] {
        IngredientList.items(from: text)
    }

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Text(verbatim: "•")
                            .foregroundStyle(Theme.Palette.accent)
                        Text(verbatim: item)
                            .font(.subheadline)
                            .foregroundStyle(Theme.Palette.navy)
                    }
                }
            }
        } label: {
            Text("Ingredients")
                .font(.headline)
                .foregroundStyle(Theme.Palette.navy)
        }
        .disclosureGroupStyle(InlineDisclosureStyle())
        .cardStyle()
    }
}

#Preview("Not OK") {
    ScanResultView(
        outcome: .found(
            Product(
                barcode: "3017620422003", name: "Nutella", brand: "Ferrero", imageURL: nil,
                ingredientsText: "sugar, palm oil, hazelnuts, skimmed milk powder",
                allergenTags: ["en:milk", "en:nuts"], traceTags: [], isIngredientsListComplete: true
            ),
            CompatibilityResult(status: .notOK, reasons: [.contains(allergenKey: "milk")])
        ),
        onRetry: {}, onDone: {}
    )
    .environment(FavoritesStore())
}

#Preview("Failed") {
    ScanResultView(outcome: .lookupFailed(barcode: "123", error: .offline), onRetry: {}, onDone: {})
        .environment(FavoritesStore())
}
