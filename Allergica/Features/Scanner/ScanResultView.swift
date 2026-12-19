import SwiftUI

/// Result of a scan: traffic-light status, product details and the reasons behind the rating.
struct ScanResultView: View {
    let outcome: ScanOutcome
    let onRetry: () -> Void
    let onDone: () -> Void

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
            }
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.Palette.background)
        .safeAreaInset(edge: .bottom) { actions }
        .presentationDragIndicator(.visible)
    }

    // MARK: - Texts

    private var headline: String {
        switch outcome {
        case let .found(_, result):
            switch result.status {
            case .ok: "OK"
            case .notOK: "Not OK"
            case .uncertain: "Uncertain"
            }
        case .notFound: "Product not found"
        case .lookupFailed: "Couldn't check"
        }
    }

    private var detail: String {
        switch outcome {
        case let .found(_, result):
            switch result.status {
            case .ok:
                "No selected allergens were found in the available product data."
            case .notOK:
                "This product contains \(allergenNames(in: result)). Do not eat it."
            case .uncertain:
                "We can't be sure this product is safe for you. Please check the packaging."
            }
        case .notFound:
            "We couldn't find this barcode. Please check the ingredients on the packaging."
        case let .lookupFailed(_, error):
            "\(message(for: error)) Please check the ingredients on the packaging."
        }
    }

    private func allergenNames(in result: CompatibilityResult) -> String {
        let keys = result.reasons.compactMap { reason -> String? in
            if case let .contains(key) = reason { key } else { nil }
        }
        return keys.map { AllergenCatalog.displayName(forKey: $0).lowercased() }
            .formatted(.list(type: .and))
    }

    private func message(for error: ProductLookupError) -> String {
        switch error {
        case .offline: "You seem to be offline."
        case .timedOut: "The product database took too long to respond."
        case .rateLimited: "Too many requests right now."
        case .serverError: "The product database is currently unavailable."
        case .invalidBarcode: "This isn't a valid product barcode."
        case .invalidResponse: "The product data couldn't be read."
        }
    }

    // MARK: - Actions

    private var actions: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("Always check the product packaging. Allergica does not provide medical advice.")
                .font(.footnote)
                .foregroundStyle(Theme.Palette.secondaryText)
                .multilineTextAlignment(.center)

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
}

// MARK: - Subviews

/// Status card at the top of the result.
private struct StatusBanner: View {
    let status: CompatibilityStatus
    let headline: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: symbol)
                .font(.system(size: Theme.Size.statusIcon, weight: .semibold))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(headline)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.Palette.navy)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private var color: Color {
        switch status {
        case .ok: Theme.Palette.statusOK
        case .notOK: Theme.Palette.statusNotOK
        case .uncertain: Theme.Palette.statusUncertain
        }
    }

    private var symbol: String {
        switch status {
        case .ok: "checkmark.circle.fill"
        case .notOK: "xmark.octagon.fill"
        case .uncertain: "exclamationmark.triangle.fill"
        }
    }
}

/// Product image, name, brand and barcode.
private struct ProductHeader: View {
    let product: Product

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ProductThumbnail(
                url: product.imageURL,
                size: Theme.Size.thumbnailHero,
                cornerRadius: Theme.Radius.card
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(product.name ?? "Unknown product")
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The reasons behind the rating, one per line.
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
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func color(for reason: CompatibilityResult.Reason) -> Color {
        if case .contains = reason { Theme.Palette.statusNotOK } else { Theme.Palette.statusUncertain }
    }

    private func text(for reason: CompatibilityResult.Reason) -> String {
        switch reason {
        case let .contains(key):
            "Contains \(AllergenCatalog.displayName(forKey: key).lowercased())"
        case let .mayContain(key):
            "May contain traces of \(AllergenCatalog.displayName(forKey: key).lowercased())"
        case let .unspecifiedType(key):
            "Contains \(AllergenCatalog.displayName(forKey: key).lowercased()), but the type isn't specified"
        case .incompleteProductData:
            "Ingredient or allergen data is incomplete"
        case .unrecognizedAllergenInfo:
            "Some allergen information couldn't be interpreted"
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

#Preview("OK") {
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
}

#Preview("Failed") {
    ScanResultView(outcome: .lookupFailed(barcode: "123", error: .offline), onRetry: {}, onDone: {})
}
