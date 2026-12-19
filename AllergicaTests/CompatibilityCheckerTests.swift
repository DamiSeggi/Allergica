@testable import Allergica
import Testing

struct CompatibilityCheckerTests {
    private let checker = CompatibilityChecker()

    private func makeProduct(
        allergens: [String]? = [],
        traces: [String] = [],
        ingredients: String? = "sugar, salt",
        isComplete: Bool = true
    ) -> Product {
        Product(
            barcode: "3017620422003",
            name: "Test",
            brand: nil,
            imageURL: nil,
            ingredientsText: ingredients,
            allergenTags: allergens,
            traceTags: traces,
            isIngredientsListComplete: isComplete
        )
    }

    // MARK: - Whole allergens

    @Test func okWhenDataIsCompleteAndNothingMatches() {
        let result = checker.evaluate(makeProduct(allergens: ["en:soybeans"]), selectedKeys: ["milk"])
        #expect(result.status == .ok)
        #expect(result.reasons.isEmpty)
    }

    @Test func notOKWhenSelectedAllergenIsListed() {
        let result = checker.evaluate(makeProduct(allergens: ["en:milk", "en:nuts"]), selectedKeys: ["milk"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "milk")])
        #expect(result.triggeredAllergenKeys == ["milk"])
    }

    @Test func notOKWhenWholeTreeNutsSelectedAndNutsListed() {
        let result = checker.evaluate(makeProduct(allergens: ["en:nuts"]), selectedKeys: ["tree_nuts"])
        #expect(result.status == .notOK)
    }

    @Test func uncertainWhenOnlyTracesMatch() {
        let result = checker.evaluate(makeProduct(traces: ["en:eggs"]), selectedKeys: ["eggs"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.mayContain(allergenKey: "eggs")])
    }

    @Test func allergenWinsOverTraces() {
        let result = checker.evaluate(
            makeProduct(allergens: ["en:milk"], traces: ["en:eggs"]),
            selectedKeys: ["milk", "eggs"]
        )
        #expect(result.status == .notOK)
    }

    // MARK: - Incomplete or unmappable data never maps to OK

    @Test func uncertainWhenAllergenFieldIsMissing() {
        let result = checker.evaluate(makeProduct(allergens: nil), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
        #expect(result.reasons.contains(.incompleteProductData))
    }

    @Test func uncertainWhenIngredientsAreMissing() {
        let result = checker.evaluate(makeProduct(ingredients: nil), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
    }

    @Test func uncertainWhenIngredientsAreBlank() {
        let result = checker.evaluate(makeProduct(ingredients: ""), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
    }

    @Test func uncertainWhenIngredientsListIsNotComplete() {
        let result = checker.evaluate(makeProduct(isComplete: false), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.incompleteProductData])
    }

    @Test func uncertainWhenAllergenTagCannotBeMapped() {
        let result = checker.evaluate(makeProduct(allergens: ["en:soybeans", "de:Sellerie"]), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.unrecognizedAllergenInfo])
    }

    @Test func uncertainWhenTraceTagCannotBeMapped() {
        let result = checker.evaluate(makeProduct(traces: ["fr:celeri"]), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
    }

    @Test func confirmedAllergenStaysNotOKWithIncompleteData() {
        let result = checker.evaluate(makeProduct(allergens: ["en:milk"], isComplete: false), selectedKeys: ["milk"])
        #expect(result.status == .notOK)
    }

    @Test func emptySelectionStillRequiresCompleteData() {
        let result = checker.evaluate(makeProduct(allergens: nil), selectedKeys: [])
        #expect(result.status == .uncertain)
    }

    // MARK: - Sub-types

    @Test func notOKWhenSelectedSubTypeIsNamedInIngredients() {
        let product = makeProduct(allergens: ["en:nuts"], ingredients: "sugar, ALMONDS (12%), cocoa")
        let result = checker.evaluate(product, selectedKeys: ["tree_nuts.almonds"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "tree_nuts.almonds")])
    }

    @Test func notOKForSubTypeMentionedInGerman() {
        let product = makeProduct(allergens: ["en:nuts"], ingredients: "Zucker, Haselnüsse (13%), Kakao")
        let result = checker.evaluate(product, selectedKeys: ["tree_nuts.hazelnuts"])
        #expect(result.status == .notOK)
    }

    @Test func uncertainWhenAllergenGroupIsPresentButSubTypeUnknown() {
        let product = makeProduct(allergens: ["en:nuts"], ingredients: "sugar, hazelnuts, cocoa")
        let result = checker.evaluate(product, selectedKeys: ["tree_nuts.almonds"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.unspecifiedType(allergenKey: "tree_nuts")])
    }

    @Test func okWhenGroupIsNotPresentAtAll() {
        let result = checker.evaluate(makeProduct(allergens: ["en:milk"]), selectedKeys: ["tree_nuts.almonds"])
        #expect(result.status == .ok)
    }

    @Test func uncertainWhenSubTypeGroupAppearsInTracesOnly() {
        let result = checker.evaluate(makeProduct(traces: ["en:nuts"]), selectedKeys: ["tree_nuts.walnuts"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.mayContain(allergenKey: "tree_nuts")])
    }

    @Test func keywordMatchesOnlyAtWordStart() {
        let product = makeProduct(allergens: ["en:gluten"], ingredients: "goat milk, wheat flour")
        let result = checker.evaluate(product, selectedKeys: ["gluten.oats"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.unspecifiedType(allergenKey: "gluten")])
    }

    @Test func compoundWordStartingWithKeywordMatches() {
        let product = makeProduct(allergens: ["en:gluten"], ingredients: "Weizenmehl, Zucker")
        let result = checker.evaluate(product, selectedKeys: ["gluten.wheat"])
        #expect(result.status == .notOK)
    }

    @Test func multipleSelectedAllergensAreAllReported() {
        let product = makeProduct(allergens: ["en:milk", "en:eggs"])
        let result = checker.evaluate(product, selectedKeys: ["milk", "eggs", "fish"])
        #expect(result.status == .notOK)
        #expect(Set(result.triggeredAllergenKeys) == ["milk", "eggs"])
    }

    // MARK: - Catalog consistency

    @Test func everyCatalogAllergenHasAnOpenFoodFactsTag() {
        for allergen in AllergenCatalog.all {
            #expect(allergen.offTag != nil, "Missing tag for \(allergen.key)")
        }
    }

    @Test func everySubTypeHasKeywords() {
        for child in AllergenCatalog.all.flatMap(\.children) {
            #expect(!child.keywords.isEmpty, "Missing keywords for \(child.key)")
        }
    }
}
