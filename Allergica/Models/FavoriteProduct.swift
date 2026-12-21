import Foundation

/// A product the user marked as a favorite, with the product data from that moment.
nonisolated struct FavoriteProduct: Identifiable, Equatable, Decodable, Sendable {
    let barcode: String
    let productName: String?
    let brand: String?
    let imageURL: URL?
    let allergenTags: [String]?
    let traceTags: [String]
    let ingredientsText: String?
    let isIngredientsListComplete: Bool
    let addedAt: Date

    /// A favorite is one product, however often it was scanned.
    var id: String { barcode }

    enum CodingKeys: String, CodingKey {
        case barcode
        case productName = "product_name"
        case brand
        case imageURL = "image_url"
        case allergenTags = "allergen_tags"
        case traceTags = "trace_tags"
        case ingredientsText = "ingredients_text"
        case isIngredientsListComplete = "ingredients_complete"
        case addedAt = "created_at"
    }
}

extension FavoriteProduct {
    init(product: Product, addedAt: Date = Date()) {
        barcode = product.barcode
        productName = product.name
        brand = product.brand
        imageURL = product.imageURL
        allergenTags = product.allergenTags
        traceTags = product.traceTags
        ingredientsText = product.ingredientsText
        isIngredientsListComplete = product.isIngredientsListComplete
        self.addedAt = addedAt
    }

    /// The stored product data.
    var product: Product {
        Product(
            barcode: barcode,
            name: productName,
            brand: brand,
            imageURL: imageURL,
            ingredientsText: ingredientsText,
            allergenTags: allergenTags,
            traceTags: traceTags,
            isIngredientsListComplete: isIngredientsListComplete
        )
    }

    /// Rates the stored product data against the current allergy selection.
    func currentStatus(selectedKeys: Set<String>) -> CompatibilityStatus {
        CompatibilityChecker().evaluate(product, selectedKeys: selectedKeys).status
    }
}
