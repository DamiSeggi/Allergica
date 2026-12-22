@testable import Allergica
import Testing

struct IngredientTextCheckerTests {
    private let checker = IngredientTextChecker()

    private func status(of text: String, selecting keys: Set<String>) -> CompatibilityStatus {
        checker.evaluate(text: text, selectedKeys: keys).status
    }

    @Test func findsSelectedAllergenInAnyLanguage() {
        #expect(status(of: "Zucker, Magermilchpulver, Kakao", selecting: ["milk"]) == .notOK)
        #expect(status(of: "sucre, lait écrémé en poudre", selecting: ["milk"]) == .notOK)
        #expect(status(of: "zucchero, burro, nocciole", selecting: ["milk"]) == .notOK)
        #expect(status(of: "Wasser, Senf, Salz", selecting: ["mustard"]) == .notOK)
    }

    @Test func reportsTheSelectedAllergenAsReason() {
        let result = checker.evaluate(text: "Zucker, Erdnüsse", selectedKeys: ["peanuts", "milk"])
        #expect(result.reasons.contains(.contains(allergenKey: "peanuts")))
        #expect(!result.reasons.contains(.contains(allergenKey: "milk")))
    }

    @Test func findsItalianTermsInTheirCommonForms() {
        #expect(status(of: "farina di frumento, glutine", selecting: ["gluten"]) == .notOK)
        #expect(status(of: "latte intero, lattosio", selecting: ["milk"]) == .notOK)
        #expect(status(of: "zucchero, formaggi", selecting: ["milk"]) == .notOK)
        #expect(status(of: "mandorle, zucchero", selecting: ["tree_nuts.almonds"]) == .notOK)
        #expect(status(of: "pistacchi tostati", selecting: ["tree_nuts.pistachios"]) == .notOK)
        #expect(status(of: "gamberetti, granchi", selecting: ["crustaceans"]) == .notOK)
        #expect(status(of: "grano duro", selecting: ["gluten.wheat"]) == .notOK)
    }

    @Test func buckwheatAndAlmondMilkAreNotMistakenForAllergens() {
        #expect(status(of: "farina di grano saraceno", selecting: ["gluten"]) == .uncertain)
        #expect(status(of: "latte di mandorle", selecting: ["milk"]) == .uncertain)
    }

    @Test func neverRatesTextAsOK() {
        let result = checker.evaluate(text: "Wasser, Salz, Zucker", selectedKeys: ["milk", "peanuts"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.readFromPhoto])
    }

    @Test func alsoReportsReadingUncertaintyWhenSomethingIsFound() {
        let result = checker.evaluate(text: "Weizenmehl", selectedKeys: ["gluten"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.readFromPhoto, .contains(allergenKey: "gluten")])
    }

    @Test func mainAllergenCoversItsSubTypes() {
        #expect(status(of: "Zucker, Haselnüsse", selecting: ["tree_nuts"]) == .notOK)
        #expect(status(of: "Hafer, Wasser", selecting: ["gluten"]) == .notOK)
    }

    @Test func selectedSubTypeIgnoresTheOthers() {
        #expect(status(of: "Haselnüsse, Zucker", selecting: ["tree_nuts.almonds"]) == .uncertain)
        #expect(status(of: "Mandeln, Zucker", selecting: ["tree_nuts.almonds"]) == .notOK)
    }

    @Test func ignoresPhrasesThatOnlyLookLikeTheAllergen() {
        #expect(status(of: "cocoa butter, sugar", selecting: ["milk"]) == .uncertain)
        #expect(status(of: "Kokosmilch, Kakaobutter", selecting: ["milk"]) == .uncertain)
        #expect(status(of: "noix de coco, sucre", selecting: ["tree_nuts"]) == .uncertain)
        #expect(status(of: "sugar, butter", selecting: ["milk"]) == .notOK)
    }

    @Test func wholeWordTermsDoNotMatchInsideOtherWords() {
        #expect(status(of: "eggplant, tomato", selecting: ["eggs"]) == .uncertain)
        #expect(status(of: "egg, sugar", selecting: ["eggs"]) == .notOK)
        #expect(status(of: "nutmeg", selecting: ["tree_nuts"]) == .uncertain)
    }

    @Test func nothingSelectedFindsNothing() {
        #expect(status(of: "Milch, Eier, Erdnüsse", selecting: []) == .uncertain)
    }
}
