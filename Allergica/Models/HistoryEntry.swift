import Foundation

/// A stored scan from the user's history.
nonisolated struct HistoryEntry: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let barcode: String
    let productName: String?
    let brand: String?
    let imageURL: URL?
    let status: CompatibilityStatus
    let triggeredAllergens: [String]
    let scannedAt: Date
    /// Product data at scan time. All `nil` for entries saved without it.
    let allergenTags: [String]?
    let traceTags: [String]?
    let ingredientsText: String?
    let isIngredientsListComplete: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case barcode
        case productName = "product_name"
        case brand
        case imageURL = "image_url"
        case status
        case triggeredAllergens = "triggered_allergens"
        case scannedAt = "scanned_at"
        case allergenTags = "allergen_tags"
        case traceTags = "trace_tags"
        case ingredientsText = "ingredients_text"
        case isIngredientsListComplete = "ingredients_complete"
    }
}

/// Product snapshot and current rating of a stored scan.
extension HistoryEntry {
    /// False for the entry of a barcode that wasn't found: it has neither a name nor product data.
    var hasProductInfo: Bool {
        productName != nil || productSnapshot != nil
    }

    /// The product data stored with the scan, if there is any.
    var productSnapshot: Product? {
        guard let isIngredientsListComplete else { return nil }
        return Product(
            barcode: barcode,
            name: productName,
            brand: brand,
            imageURL: imageURL,
            ingredientsText: ingredientsText,
            allergenTags: allergenTags,
            traceTags: traceTags ?? [],
            isIngredientsListComplete: isIngredientsListComplete
        )
    }

    /// Rates the stored product data against the current allergy selection.
    /// Entries without product data keep a stored warning, but never a stored "OK".
    func currentStatus(selectedKeys: Set<String>) -> CompatibilityStatus {
        currentStatus { CompatibilityChecker().evaluate($0, selectedKeys: selectedKeys).status }
    }

    /// Same, with the given way to rate the stored product data, e.g. one that remembers earlier ratings.
    func currentStatus(rating: (Product) -> CompatibilityStatus) -> CompatibilityStatus {
        if let product = productSnapshot {
            return rating(product)
        }
        return status == .ok ? .uncertain : status
    }
}
