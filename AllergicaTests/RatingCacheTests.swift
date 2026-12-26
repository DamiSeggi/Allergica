@testable import Allergica
import Testing

struct RatingCacheTests {
    private func product(allergens: [String], barcode: String = "3017620422003") -> Product {
        Product(
            barcode: barcode, name: "Test", brand: nil, imageURL: nil, ingredientsText: "sugar, salt",
            allergenTags: allergens, traceTags: [], isIngredientsListComplete: true
        )
    }

    @Test func ratesAProductLikeTheChecker() {
        let cache = RatingCache()
        let milk = product(allergens: ["en:milk"])
        #expect(cache.status(of: milk, selectedKeys: ["milk"]) == .notOK)
        #expect(cache.status(of: milk, selectedKeys: ["milk"]) == .notOK)
        #expect(cache.status(of: product(allergens: []), selectedKeys: ["milk"]) == .ok)
    }

    @Test func aChangedAllergySelectionIsRatedAgain() {
        let cache = RatingCache()
        let milk = product(allergens: ["en:milk"])
        #expect(cache.status(of: milk, selectedKeys: ["eggs"]) == .ok)
        #expect(cache.status(of: milk, selectedKeys: ["milk"]) == .notOK)
        #expect(cache.status(of: milk, selectedKeys: ["eggs"]) == .ok)
    }

    @Test func changedProductDataIsRatedAgain() {
        let cache = RatingCache()
        #expect(cache.status(of: product(allergens: []), selectedKeys: ["milk"]) == .ok)
        #expect(cache.status(of: product(allergens: ["en:milk"]), selectedKeys: ["milk"]) == .notOK)
    }
}
