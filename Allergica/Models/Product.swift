import Foundation

/// Product data from Open Food Facts that is relevant for the allergy check.
nonisolated struct Product: Equatable, Sendable {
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

    /// The product's page on Open Food Facts.
    var openFoodFactsPageURL: URL? {
        URL(string: "https://world.openfoodfacts.org/product/\(barcode)")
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
