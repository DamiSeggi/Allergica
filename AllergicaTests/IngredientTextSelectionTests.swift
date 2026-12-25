@testable import Allergica
import Foundation
import Testing

struct IngredientTextSelectionTests {
    private let dutch = "Suiker, cacaomassa, hazelnoten 12%, palmolie, cacaoboter, magere cacaopoeder, volle melk, zout"
    private let english = "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, skimmed cocoa powder, whole milk, salt"
    private let german = "Zucker, Kakaomasse, Haselnüsse (12 %), Palmöl, Kakaobutter, Magerkakaopulver, Vollmilch, Salz"

    // MARK: - Choosing

    @Test func aReadablePrintedTextIsKept() {
        let printed = "Wasser, Zucker, Weizenmehl, Palmöl, Salz, natürliches Aroma"
        #expect(IngredientTextSelection.choose(printed: printed, translations: [english]) == printed)
    }

    @Test func aReadableTranslationReplacesAnUnreadablePrintedText() {
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [english]) == english)
    }

    @Test func theFirstSuitableTranslationInTheGivenOrderIsChosen() {
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [nil, german, english]) == german)
    }

    @Test func aTranslationThatIsACopyOfThePrintedTextIsSkipped() {
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [dutch, german]) == german)
    }

    @Test func aTranslationInAnotherUnreadableLanguageIsSkipped() {
        let swedish = "Socker, kakaomassa, hasselnötter 12%, palmolja, kakaosmör, skummat kakaopulver, mjölk, salt"
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [swedish, english]) == english)
    }

    @Test func aTooShortTranslationDoesNotReplaceThePrintedText() {
        #expect(IngredientTextSelection.choose(printed: dutch, translations: ["Sugar, cocoa mass"]) == dutch)
    }

    @Test func aTranslationWithEnoughIngredientsIsAccepted() {
        let almostComplete = "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, cocoa powder, whole milk"
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [almostComplete]) == almostComplete)
    }

    @Test func thePrintedTextIsKeptWithoutAnyTranslation() {
        #expect(IngredientTextSelection.choose(printed: dutch, translations: [nil, nil]) == dutch)
        #expect(IngredientTextSelection.choose(printed: dutch, translations: []) == dutch)
    }

    @Test func aMissingPrintedTextStaysMissing() {
        #expect(IngredientTextSelection.choose(printed: nil, translations: [english]) == nil)
    }

    // MARK: - Rating

    @Test func aProductInAnUnreadableLanguageIsReadThroughItsTranslation() {
        let checker = CompatibilityChecker()
        func product(_ text: String) -> Product {
            Product(
                barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: text,
                allergenTags: [], traceTags: [], isIngredientsListComplete: true
            )
        }
        let printed = checker.evaluate(product(dutch), selectedKeys: ["milk"])
        #expect(printed.status == .uncertain)
        #expect(printed.reasons.contains(.unsupportedIngredientLanguage))

        let chosen = IngredientTextSelection.choose(printed: dutch, translations: [english]) ?? dutch
        let translated = checker.evaluate(product(chosen), selectedKeys: ["milk"])
        #expect(translated.status == .notOK)
        #expect(translated.reasons == [.contains(allergenKey: "milk")])
    }
}
