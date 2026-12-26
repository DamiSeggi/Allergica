import SwiftUI

/// Result of a scan: traffic-light status, product details and the reasons behind the rating.
struct ScanResultView: View {
    let outcome: ScanOutcome
    let onRetry: () -> Void
    let onDone: () -> Void
    /// Opens the camera to photograph the ingredients; offered on uncertain results.
    var onPhotograph: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(NetworkMonitor.self) private var network

    /// At accessibility text sizes a pinned footer would leave little room for the result.
    private var isDisclaimerInline: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                if case .ingredientsPhoto = outcome {
                    PhotoBadge()
                }

                StatusBanner(appearance: outcome.appearance, headline: headline, detail: detail)

                details

                reportLink

                if isDisclaimerInline {
                    disclaimer
                }
            }
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.Palette.background)
        .safeAreaInset(edge: .bottom) { actions }
        .offlineNotice()
        .presentationDragIndicator(.visible)
        .favoritesErrorAlert()
    }

    @ViewBuilder private var details: some View {
        switch outcome {
        case let .found(product, result):
            ProductHeader(product: product, result: result)
            if !result.reasons.isEmpty {
                ReasonList(reasons: result.reasons)
            }
            if let ingredients = product.ingredientsText {
                IngredientsCard(text: ingredients)
            }
        case let .ingredientsPhoto(text, result):
            ReasonList(reasons: result.reasons)
            IngredientsCard(title: "Recognized text", text: text)
        case .notFound, .lookupFailed:
            EmptyView()
        }
    }

    /// Leads to the Open Food Facts form where the product's data can be corrected, or the missing product added.
    @ViewBuilder private var reportLink: some View {
        if network.isOnline, let target = reportTarget {
            Link(destination: target.url) {
                Label(target.title, systemImage: "flag")
                    .font(.subheadline.weight(.semibold))
            }
            .accessibilityHint("Opens Open Food Facts in your browser")
        }
    }

    private var reportTarget: (title: LocalizedStringResource, url: URL)? {
        switch outcome {
        case let .found(product, _):
            Product.openFoodFactsEditURL(forBarcode: product.barcode).map { ("Report wrong or missing data", $0) }
        case let .notFound(barcode):
            Product.openFoodFactsAddURL(forBarcode: barcode).map { ("Add this product on Open Food Facts", $0) }
        case .lookupFailed, .ingredientsPhoto:
            nil
        }
    }

    // MARK: - Texts

    private var headline: String {
        switch outcome {
        case let .found(_, result), let .ingredientsPhoto(_, result):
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
        case let .ingredientsPhoto(_, result):
            if result.status == .notOK {
                String(localized: "The text we read contains \(allergenNames(in: result)). Do not eat the product.")
            } else {
                String(
                    localized: "None of your allergens were found, but the text may be incomplete. Check the packaging."
                )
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

            // Without a connection there is no scanner to go back to, so the sheet is only closed by swiping.
            VStack(spacing: Theme.Spacing.sm) {
                if case .lookupFailed = outcome {
                    Button("Try again", action: onRetry)
                        .buttonStyle(PrimaryButtonStyle())
                    if network.isOnline {
                        Button("Scan another product", action: onDone)
                            .buttonStyle(SecondaryButtonStyle())
                    }
                } else if network.isOnline {
                    Button("Scan another product", action: onDone)
                        .buttonStyle(PrimaryButtonStyle())
                }
                if let onPhotograph, let title = photographTitle {
                    Button(action: onPhotograph) { Text(title) }
                        .buttonStyle(SecondaryButtonStyle())
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Palette.background)
    }

    /// The photo button is offered wherever the result is uncertain, e.g. the product wasn't found.
    private var photographTitle: LocalizedStringResource? {
        guard outcome.status == .uncertain else { return nil }
        if case .ingredientsPhoto = outcome {
            return "Photograph again"
        }
        return "Photograph the ingredients on the packaging"
    }

    private var disclaimer: some View {
        Text(Disclaimer.packagingNotice)
            .font(.footnote)
            .foregroundStyle(Theme.Palette.secondaryText)
            .multilineTextAlignment(.center)
    }
}

// MARK: - Subviews

/// Marks a result that was created from a photo of the packaging instead of product data.
private struct PhotoBadge: View {
    var body: some View {
        Label("Created from a photo of the packaging", systemImage: "camera.fill")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.Palette.accent)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.Palette.selectedFill, in: Capsule())
    }
}

/// Status card at the top of the result: large symbol, headline and explanation.
private struct StatusBanner: View {
    let appearance: StatusAppearance
    let headline: String
    let detail: String
    @ScaledMetric(relativeTo: .largeTitle) private var iconSize = Theme.Size.heroIcon

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: appearance.symbol)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(appearance.color)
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
        .tinted(appearance.color, cornerRadius: Theme.Radius.card)
        .accessibilityElement(children: .combine)
    }
}

/// Product summary with the favorite and share buttons, which are offered while there is a connection.
private struct ProductHeader: View {
    let product: Product
    let result: CompatibilityResult

    @Environment(NetworkMonitor.self) private var network

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ProductSummary(product: product)
                .accessibilityElement(children: .combine)

            if network.isOnline {
                VStack(spacing: 0) {
                    FavoriteButton(product: product)
                    ShareButton(product: product, result: result)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// The ingredients as a collapsible list.
private struct IngredientsCard: View {
    var title: LocalizedStringResource = "Ingredients"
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
            Text(title)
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
    .environment(NetworkMonitor())
}

#Preview("Failed") {
    ScanResultView(outcome: .lookupFailed(barcode: "123", error: .offline), onRetry: {}, onDone: {})
        .environment(FavoritesStore())
        .environment(NetworkMonitor())
}
