@testable import Allergica
import Foundation
import Testing

struct TraceStatementTests {
    private let checker = CompatibilityChecker()

    private func product(_ ingredients: String, allergens: [String]? = []) -> Product {
        Product(
            barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: ingredients,
            allergenTags: allergens, traceTags: [], isIngredientsListComplete: true
        )
    }

    // MARK: - Splitting the text

    @Test func splitSeparatesTheTraceStatementFromTheIngredients() {
        let text = IngredientTerms.split("Sugar, cocoa mass. May contain traces of hazelnuts and milk. Store dry.")
        #expect(text.ingredients.contains("sugar"))
        #expect(text.ingredients.contains("store dry"))
        #expect(!text.ingredients.contains("milk"))
        #expect(text.traces.contains("hazelnuts"))
    }

    @Test func aDecimalPointDoesNotEndTheStatement() {
        let text = IngredientTerms.split("Farine de blé. Peut contenir 0.5% de lait, soja. Sel.")
        #expect(text.traces.contains("soja"))
        #expect(text.ingredients.contains("farine"))
        #expect(text.ingredients.contains("sel"))
    }

    @Test func aTextWithoutAStatementIsAllIngredients() {
        let text = IngredientTerms.split("Water, sugar, milk powder")
        #expect(text.ingredients.contains("milk powder"))
        #expect(text.traces.isEmpty)
    }

    @Test func statementsAreRecognizedInEveryLanguage() {
        let statements = [
            "Kann Spuren von Milch enthalten.",
            "Enthält Spuren von Milch.",
            "Peut contenir des traces de lait.",
            "Può contenere tracce di latte.",
            "Puede contener trazas de leche.",
            "Produced in a facility that handles milk."
        ]
        for statement in statements {
            let text = IngredientTerms.split("Zucker. " + statement)
            #expect(text.ingredients.contains("zucker"), "\(statement)")
            #expect(text.traces.contains("milch") || text.traces.contains("lait") || text.traces.contains("latte")
                || text.traces.contains("leche") || text.traces.contains("milk"), "\(statement)")
            #expect(text.ingredients.range(of: "milch") == nil, "\(statement)")
        }
    }

    // MARK: - Rating

    @Test func anAllergenOnlyNamedAsATraceIsUncertain() {
        let result = checker.evaluate(
            product("Sugar, cocoa. May contain traces of milk, soy."), selectedKeys: ["milk"]
        )
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.mayContain(allergenKey: "milk")])
    }

    @Test func aDeclaredAllergenStaysNotOKNextToATraceStatement() {
        let text = "Skimmed milk powder, sugar. Peut contenir des traces de soja."
        #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .notOK)
        let soy = checker.evaluate(product(text), selectedKeys: ["soybeans"])
        #expect(soy.status == .uncertain)
        #expect(soy.reasons == [.mayContain(allergenKey: "soybeans")])
    }

    @Test func aTraceOfAnotherSubTypeDoesNotCount() {
        let hazelnuts = product("Sugar. May contain hazelnuts.")
        #expect(checker.evaluate(hazelnuts, selectedKeys: ["tree_nuts.almonds"]).status == .ok)
        let almonds = product("Sugar. May contain almonds.")
        #expect(checker.evaluate(almonds, selectedKeys: ["tree_nuts.almonds"]).status == .uncertain)
    }

    @Test func aTextAfterTheEndOfTheStatementIsStillSearched() {
        let result = checker.evaluate(
            product("Sugar. May contain milk. Ingredients of the filling: egg."), selectedKeys: ["eggs"]
        )
        #expect(result.status == .notOK)
    }

    // MARK: - Where a statement ends

    @Test func aStatementWithoutAPeriodEndsAfterTheGermanClosingVerb() {
        let text = "Kann Spuren von Sesam enthalten, Weizenmehl, Eier, Haselnüsse"
        let split = IngredientTerms.split(text)
        #expect(split.traces.contains("sesam"))
        #expect(!split.traces.contains("eier"))
        #expect(split.ingredients.contains("eier"))
        #expect(checker.evaluate(product(text), selectedKeys: ["eggs"]).status == .notOK)
        #expect(checker.evaluate(product(text), selectedKeys: ["sesame"]).status == .uncertain)
    }

    @Test func aGermanStatementWithAListKeepsTheWholeList() {
        let text = "Wasser, Zucker. Kann enthalten: Nüsse, glutenhaltiges Getreide"
        let split = IngredientTerms.split(text)
        #expect(split.traces.contains("glutenhaltiges"))
        #expect(!split.ingredients.contains("glutenhaltiges"))
        #expect(checker.evaluate(product(text), selectedKeys: ["gluten"]).status == .uncertain)
        #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .ok)
    }

    @Test func aStatementEndsAtALineBreak() {
        let text = "May contain traces of milk\nWheat flour, eggs"
        #expect(checker.evaluate(product(text), selectedKeys: ["eggs"]).status == .notOK)
        #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .uncertain)
    }

    @Test func aStatementEndsBeforeTheHeadingOfTheIngredientList() {
        let text = "May contain milk Ingredients: flour, egg"
        #expect(checker.evaluate(product(text), selectedKeys: ["eggs"]).status == .notOK)
        #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .uncertain)
    }

    // MARK: - Denials inside a statement

    @Test func aDeniedAllergenInParenthesesIsNotATrace() {
        let text = "Zucker. Kann Spuren von Schalenfrüchten (keine Erdnüsse) enthalten."
        #expect(checker.evaluate(product(text), selectedKeys: ["peanuts"]).status == .ok)
        #expect(checker.evaluate(product(text), selectedKeys: ["tree_nuts"]).status == .uncertain)
    }

    @Test func aDenialAfterACommaIsNotATraceInEveryLanguage() {
        let statements = [
            "May contain milk, but no peanuts.",
            "May contain milk, not peanuts or soy.",
            "Peut contenir du lait, sans arachides.",
            "Può contenere latte, non arachidi.",
            "Puede contener leche, sin cacahuetes.",
            "Kann Spuren von Milch enthalten, ohne Erdnüsse.",
            "Kann Spuren von Milch enthalten, aber keine Erdnüsse."
        ]
        for statement in statements {
            let text = "Sugar. " + statement
            #expect(checker.evaluate(product(text), selectedKeys: ["peanuts"]).status == .ok, "\(statement)")
            #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .uncertain, "\(statement)")
        }
    }

    @Test func allergensListedBesideADenialStillCount() {
        let text = "Sugar. May contain milk, no peanuts, soy."
        #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .uncertain)
        #expect(checker.evaluate(product(text), selectedKeys: ["soybeans"]).status == .uncertain)
        #expect(checker.evaluate(product(text), selectedKeys: ["peanuts"]).status == .ok)
    }

    @Test func aStatementThatDeniesTracesHasNone() {
        let text = "Sugar. Kann keine Spuren von Nüssen enthalten."
        let split = IngredientTerms.split(text)
        #expect(!split.traces.contains("nuss"))
        #expect(!split.ingredients.contains("nuss"))
        #expect(checker.evaluate(product(text), selectedKeys: ["tree_nuts"]).status == .ok)
    }
}
