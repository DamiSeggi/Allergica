@testable import Allergica
import Foundation
import NaturalLanguage
import Testing

struct TmpRating { 
    struct Item: Decodable {
        let code: String
        let ingredients_text: String
        let allergens_tags: [String]?
        let traces_tags: [String]?
        let states_tags: [String]?
    }

    @Test func probe() throws {
        let items = try JSONDecoder().decode([Item].self, from: Data(contentsOf: URL(fileURLWithPath: "/private/tmp/claude-501/s/802876852201/scratchpad/nlpt/oracle2/rating_raw.json")))
        let keys = AllergenCatalog.all.flatMap { [$0] + $0.children }.map(\.key)
        let checker = CompatibilityChecker()
        var out = ""
        for item in items {
            let recognizer = NLLanguageRecognizer()
            recognizer.processString(item.ingredients_text)
            let lang = recognizer.dominantLanguage?.rawValue ?? "und"
            let product = Product(
                barcode: item.code, name: "T", brand: nil, imageURL: nil, ingredientsText: item.ingredients_text,
                allergenTags: item.allergens_tags, traceTags: item.traces_tags ?? [],
                isIngredientsListComplete: (item.states_tags ?? []).contains("en:ingredients-completed")
            )
            for key in keys {
                out += "\(item.code)|\(lang)|\(key)|\(checker.evaluate(product, selectedKeys: [key]).status)\n"
            }
        }
        try out.write(toFile: "/private/tmp/claude-501/s/802876852201/scratchpad/nlpt/oracle2/rating_new.txt", atomically: true, encoding: .utf8)
    }
}
