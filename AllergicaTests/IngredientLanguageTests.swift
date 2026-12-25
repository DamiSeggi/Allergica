@testable import Allergica
import Testing

struct IngredientLanguageTests {
    private let checker = CompatibilityChecker()

    private func product(_ ingredients: String?, allergens: [String]? = []) -> Product {
        Product(
            barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: ingredients,
            allergenTags: allergens, traceTags: [], isIngredientsListComplete: true
        )
    }

    // MARK: - Recognition

    @Test func textsInSupportedLanguagesAreReadable() {
        let texts = [
            "Water, sugar, wheat flour, palm oil, salt, emulsifier (soy lecithin), natural flavouring",
            "Wasser, Zucker, Weizenmehl, Palmöl, Salz, Emulgator (Sojalecithin), natürliches Aroma",
            "Eau, sucre, farine de blé, huile de palme, sel, émulsifiant (lécithine de soja), arôme naturel",
            "Acqua, zucchero, farina di frumento, olio di palma, sale, emulsionante (lecitina di soia)",
            "Agua, azúcar, harina de trigo, aceite de palma, sal, emulsionante (lecitina de soja)"
        ]
        for text in texts {
            #expect(IngredientLanguage.isReadable(text), "\(text)")
        }
    }

    @Test func textsInOtherLanguagesAreNotReadable() {
        let texts = [
            "geëmulgeerde saus op oliebasis met kruiden, ingredienten: ongeharde koolzaadolie 60%, water",
            "Durumvete, vatten. Kan innehålla spår av sojabönor och senap. Innehåller gluten",
            "生牛乳(≥99.9%)、乳酸乳球菌乳亚种、乳脂 乳球菌、唾液链球菌嗜热亚种、德氏乳杆菌保加利亚亚种",
            "المکونات: حليب بدون قشدة، سكر، مستحضرات الفواکه قشدة، مسحوق الحليب بدون قشدة، زبدة",
            "Pastörize inek sütü, peynir mayası, stabilizör (kalsiyum klorür), tuz, mikrobiyal enzim"
        ]
        for text in texts {
            #expect(!IngredientLanguage.isReadable(text), "\(text)")
        }
    }

    @Test func aLabelInSeveralLanguagesIsReadableWhenASupportedLanguageDominates() {
        let text = "Pasteurised cream, lactic acid culture, stabiliser. Crème pasteurisée, ferments lactiques, "
            + "stabilisant. Pasteurisierte Sahne, Milchsäurekulturen"
        #expect(IngredientLanguage.isReadable(text))
    }

    @Test func aLabelWithAnUnsupportedLanguageAsItsMainPartIsNotReadable() {
        let text = "gerookt spek - lard fumé - smoked bacon ingredients: buikspek 96%, rivet-geiodeerd zout, glucosestroop"
        #expect(!IngredientLanguage.isReadable(text))
    }

    @Test func aTextTooShortToTellTheLanguageIsReadable() {
        #expect(IngredientLanguage.isReadable("Zucker"))
        #expect(IngredientLanguage.isReadable("牛乳"))
        #expect(IngredientLanguage.isReadable(""))
    }

    // MARK: - Rating

    @Test func anUnreadableTextIsUncertainInsteadOfOK() {
        let result = checker.evaluate(product("生牛乳、乳酸乳球菌乳亚种、乳脂 乳球菌、唾液链球菌嗜热亚种"), selectedKeys: ["milk"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.unsupportedIngredientLanguage])
    }

    @Test func anUnreadableTextStaysNotOKWhenATagConfirmsTheAllergen() {
        let result = checker.evaluate(
            product("Durumvete, vatten. Kan innehålla spår av sojabönor och senap.", allergens: ["en:gluten"]),
            selectedKeys: ["gluten"]
        )
        #expect(result.status == .notOK)
        #expect(result.triggeredAllergenKeys == ["gluten"])
    }

    @Test func aReadableTextIsNotAffected() {
        let result = checker.evaluate(product("Wasser, Zucker, Salz, Zitronensäure"), selectedKeys: ["milk"])
        #expect(result.status == .ok)
        #expect(result.reasons.isEmpty)
    }

    @Test func aMissingTextAddsNoLanguageReason() {
        let result = checker.evaluate(product(nil), selectedKeys: ["milk"])
        #expect(result.reasons == [.incompleteProductData])
    }
}
