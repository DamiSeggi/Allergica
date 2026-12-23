import Foundation

nonisolated extension IngredientTerms {
    /// An ingredient text divided into the ingredients and the statements about traces. Both parts are
    /// diacritic-folded and lowercased.
    struct SplitText {
        /// The text without the trace statements.
        let ingredients: String
        /// Only the trace statements, such as "may contain traces of milk."
        let traces: String
    }

    /// Divides the text into the ingredients and the statements about traces and shared production. A statement
    /// runs from its marker to the end of the sentence. The text is searched for allergens separately, because
    /// an allergen named as a trace is possibly present, not contained.
    static func split(_ text: String) -> SplitText {
        var ingredients = ""
        var traces = ""
        var rest = Substring(text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil))

        while let marker = traceMarkers.compactMap({ rest.range(of: $0) }).min(by: { $0.lowerBound < $1.lowerBound }) {
            let statement = rest[marker.lowerBound...]
            let end = sentenceEnd(in: statement)
            ingredients += rest[..<marker.lowerBound] + " "
            traces += statement[..<end] + " "
            rest = statement[end...]
        }
        return SplitText(ingredients: ingredients + rest, traces: traces)
    }

    /// The index after the first period that ends a sentence, so a decimal point does not count.
    private static func sentenceEnd(in text: Substring) -> Substring.Index {
        var index = text.startIndex
        while index < text.endIndex {
            let next = text.index(after: index)
            if text[index] == ".", next == text.endIndex || text[next].isWhitespace {
                return next
            }
            index = next
        }
        return text.endIndex
    }

    /// Phrases that start a statement about traces or shared production in English, German, French, Italian and
    /// Spanish, without diacritics and in lowercase.
    private static let traceMarkers = [
        "may contain", "may also contain", "might contain", "can contain", "could contain",
        "traces of", "trace of", "facility that", "facility which",
        "kann ", "spuren von", "enthalt spuren",
        "peut contenir", "peuvent contenir", "traces d", "atelier qui",
        "puo contenere", "potrebbe contenere", "tracce d", "stabilimento che",
        "puede contener", "trazas de"
    ]
}
