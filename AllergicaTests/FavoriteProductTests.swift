@testable import Allergica
import Foundation
import Testing

struct FavoriteProductTests {
    private let product = Product(
        barcode: "3017620422003",
        name: "Test",
        brand: "Brand",
        imageURL: URL(string: "https://example.com/image.jpg"),
        ingredientsText: "sugar, milk",
        allergenTags: ["en:milk"],
        traceTags: ["en:nuts"],
        isIngredientsListComplete: true
    )

    @Test func storesAndRestoresTheProductData() {
        let favorite = FavoriteProduct(product: product)
        #expect(favorite.product == product)
    }

    @Test func isIdentifiedByItsBarcode() {
        #expect(FavoriteProduct(product: product).id == product.barcode)
    }

    @Test func statusFollowsTheCurrentAllergySelection() {
        let favorite = FavoriteProduct(product: product)
        #expect(favorite.currentStatus(selectedKeys: ["eggs"]) == .ok)
        #expect(favorite.currentStatus(selectedKeys: ["milk"]) == .notOK)
    }

    @Test func decodesARowOfTheFavoritesTable() throws {
        let json = """
        {
            "barcode": "3017620422003",
            "product_name": "Test",
            "brand": null,
            "image_url": null,
            "allergen_tags": ["en:milk"],
            "trace_tags": [],
            "ingredients_text": "sugar, milk",
            "ingredients_complete": true,
            "created_at": "2026-12-21T10:00:00Z"
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let favorite = try decoder.decode(FavoriteProduct.self, from: Data(json.utf8))
        #expect(favorite.barcode == "3017620422003")
        #expect(favorite.productName == "Test")
        #expect(favorite.brand == nil)
        #expect(favorite.allergenTags == ["en:milk"])
        #expect(favorite.isIngredientsListComplete)
    }
}
