import Foundation

/// Product data from Open Food Facts that is relevant for the allergy check.
nonisolated struct Product: Equatable, Hashable, Sendable {
    let barcode: String
    let name: String?
    let brand: String?
    let imageURL: URL?
    let ingredientsText: String?
    /// Allergen tags such as `en:milk`. `nil` when the source provides no allergen field at all.
    let allergenTags: [String]?
    /// "May contain" tags such as `en:nuts`.
    let traceTags: [String]
    /// True when contributors marked the ingredients list as complete.
    let isIngredientsListComplete: Bool

    private static let openFoodFactsBase = "https://world.openfoodfacts.org"

    /// The product's page on Open Food Facts.
    var openFoodFactsPageURL: URL? {
        URL(string: "\(Self.openFoodFactsBase)/product/\(barcode)")
    }

    /// The form on Open Food Facts to correct the data of a product. Open Food Facts asks to sign in or register
    /// first.
    static func openFoodFactsEditURL(forBarcode barcode: String) -> URL? {
        URL(string: "\(openFoodFactsBase)/cgi/product.pl?type=edit&code=\(barcode)")
    }

    /// The form on Open Food Facts to add a product that does not exist there yet. The edit form of such a barcode
    /// does not exist, so it needs this entry. Open Food Facts asks to sign in or register first.
    static func openFoodFactsAddURL(forBarcode barcode: String) -> URL? {
        URL(string: "\(openFoodFactsBase)/cgi/product.pl?type=search_or_add&action=process&code=\(barcode)")
    }

    /// Shown wherever a product has no name in the source data.
    static let unknownName: LocalizedStringResource = "Unknown product"

    /// The product name, or a placeholder if the source has none.
    var displayName: String {
        name ?? String(localized: Self.unknownName)
    }

    var hasIngredientsText: Bool {
        ingredientsText?.isEmpty == false
    }
}
