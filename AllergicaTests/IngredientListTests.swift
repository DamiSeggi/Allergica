@testable import Allergica
import Testing

struct IngredientListTests {
    @Test func splitsTopLevelEntries() {
        let items = IngredientList.items(from: "sugar, palm oil, cocoa")
        #expect(items == ["Sugar", "Palm oil", "Cocoa"])
    }

    @Test func keepsBracketedSubIngredientsTogether() {
        let items = IngredientList.items(from: "sugar, emulsifier (lecithins, soya), vanillin")
        #expect(items == ["Sugar", "Emulsifier (lecithins, soya)", "Vanillin"])
    }

    @Test func doesNotSplitDecimalCommas() {
        let items = IngredientList.items(from: "MAGERMILCHPULVER (8,7 %), Zucker 8,5 %, Kakao")
        #expect(items == ["Magermilchpulver (8,7 %)", "Zucker 8,5 %", "Kakao"])
    }

    @Test func convertsEntriesInCapitalsOnly() {
        let items = IngredientList.items(from: "HASELNÜSSE (13%), skimmed MILK powder")
        #expect(items == ["Haselnüsse (13%)", "Skimmed MILK powder"])
    }

    @Test func removesLabelAndTrailingPunctuation() {
        let items = IngredientList.items(from: "Zutaten: Zucker, Palmöl.")
        #expect(items == ["Zucker", "Palmöl"])
    }

    @Test func splitsOnSemicolonsAndIgnoresEmptyEntries() {
        let items = IngredientList.items(from: "flour; salt,, water ,")
        #expect(items == ["Flour", "Salt", "Water"])
    }

    @Test func collapsesWhitespaceAndNewlines() {
        let items = IngredientList.items(from: "sugar,\n  palm   oil")
        #expect(items == ["Sugar", "Palm oil"])
    }

    @Test func emptyTextHasNoEntries() {
        #expect(IngredientList.items(from: "  ").isEmpty)
    }
}
