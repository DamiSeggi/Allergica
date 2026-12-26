@testable import Allergica
import Foundation
import Testing

struct IngredientTextSelectionTests {
    private let hungarian = "Cukor, kakaómassza, mogyoró 12%, pálmaolaj, kakaóvaj, sovány tejpor, só, emulgeálószer"
    private let english = "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, skimmed cocoa powder, whole milk, salt"
    private let german = "Zucker, Kakaomasse, Haselnüsse (12 %), Palmöl, Kakaobutter, Magerkakaopulver, Vollmilch, Salz"

    // MARK: - Choosing

    @Test func aReadablePrintedTextIsKept() {
        let printed = "Wasser, Zucker, Weizenmehl, Palmöl, Salz, natürliches Aroma"
        #expect(IngredientTextSelection.choose(printed: printed, translations: [english]) == printed)
    }

    @Test func aReadableTranslationReplacesAnUnreadablePrintedText() {
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [english]) == english)
    }

    @Test func theFirstSuitableTranslationInTheGivenOrderIsChosen() {
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [nil, german, english]) == german)
    }

    @Test func aTranslationThatIsACopyOfThePrintedTextIsSkipped() {
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [hungarian, german]) == german)
    }

    @Test func aTranslationInAnotherUnreadableLanguageIsSkipped() {
        let finnish = "Sokeri, kaakaomassa, hasselpähkinä 12%, palmuöljy, kaakaovoi, rasvaton maitojauhe, suola, hapatin"
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [finnish, english]) == english)
    }

    @Test func aTooShortTranslationDoesNotReplaceThePrintedText() {
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: ["Sugar, cocoa mass"]) == hungarian)
    }

    @Test func aTranslationWithEnoughIngredientsIsAccepted() {
        let almostComplete = "Sugar, cocoa mass, hazelnuts 12%, palm oil, cocoa butter, cocoa powder, whole milk"
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [almostComplete]) == almostComplete)
    }

    @Test func thePrintedTextIsKeptWithoutAnyTranslation() {
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: [nil, nil]) == hungarian)
        #expect(IngredientTextSelection.choose(printed: hungarian, translations: []) == hungarian)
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
        let printed = checker.evaluate(product(hungarian), selectedKeys: ["milk"])
        #expect(printed.status == .uncertain)
        #expect(printed.reasons.contains(.unsupportedIngredientLanguage))

        let chosen = IngredientTextSelection.choose(printed: hungarian, translations: [english]) ?? hungarian
        let translated = checker.evaluate(product(chosen), selectedKeys: ["milk"])
        #expect(translated.status == .notOK)
        #expect(translated.reasons == [.contains(allergenKey: "milk")])
    }
}
