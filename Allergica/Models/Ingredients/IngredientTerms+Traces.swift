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
    /// runs from its marker to its end (see `statementEnd`) and keeps only what it affirms: negated parts such as
    /// "(keine Erdnüsse)" are dropped. The text is searched for allergens separately, because an allergen named
    /// as a trace is possibly present, not contained.
    static func split(_ text: String) -> SplitText {
        var ingredients = ""
        var traces = ""
        var rest = Substring(text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil))

        while let marker = firstMarker(in: rest) {
            let statement = rest[marker.lowerBound...]
            let end = statementEnd(in: statement)
            ingredients += rest[..<marker.lowerBound] + " "
            traces += withoutNegatedParts(String(statement[..<end])) + " "
            rest = statement[end...]
        }
        return SplitText(ingredients: ingredients + rest, traces: traces)
    }

    /// The earliest trace marker that starts a word, so "kan " does not match inside "Balkan ".
    private static func firstMarker(in text: Substring) -> Range<Substring.Index>? {
        traceMarkers.compactMap { marker -> Range<Substring.Index>? in
            var from = text.startIndex
            while let range = text.range(of: marker, range: from ..< text.endIndex) {
                if range.lowerBound == text.startIndex || !text[text.index(before: range.lowerBound)].isLetter {
                    return range
                }
                from = text.index(after: range.lowerBound)
            }
            return nil
        }.min { $0.lowerBound < $1.lowerBound }
    }

    /// The index where the statement at the start of the text ends: at the end of its sentence, at a line break,
    /// before a heading such as "Zutaten:", or, in German "kann Spuren von … enthalten", after the closing verb and
    /// a denial that directly follows it. Without these limits a statement that lacks a final period would take in the
    /// ingredients that follow.
    private static func statementEnd(in statement: Substring) -> Substring.Index {
        var end = sentenceEnd(in: statement)
        let sentence = statement[..<end]
        var limits: [Substring.Index?] = [
            sentence.firstIndex(of: "\n").map { sentence.index(after: $0) },
            headings.compactMap { sentence.range(of: $0)?.lowerBound }.min()
        ]
        if statement.hasPrefix("kann ") || statement.hasPrefix("kan ") {
            limits.append(closingVerbEnd(in: sentence).map { endOfDenial(in: sentence, startingAt: $0) })
        }
        for limit in limits.compactMap(\.self) where limit < end {
            end = limit
        }
        return end
    }

    /// The index after the verb that closes a German statement. A verb followed by a colon opens a list instead, as
    /// in "Kann enthalten: Nüsse, Milch", and closes nothing.
    private static func closingVerbEnd(in sentence: Substring) -> Substring.Index? {
        closingVerbs.compactMap { verb in
            guard let range = sentence.range(of: verb) else { return nil }
            let isListOpener = sentence[range.upperBound...].drop(while: \.isWhitespace).first == ":"
            return isListOpener ? nil : range.upperBound
        }.min()
    }

    /// The end of a denial that directly follows the given index, as in "… enthalten, aber keine Erdnüsse", else
    /// the given index.
    private static func endOfDenial(in text: Substring, startingAt index: Substring.Index) -> Substring.Index {
        let pattern = "^\\s*,?\\s*(aber|jedoch|but|mais|ma|pero|maar|mas)?\\s*" + negatedPart
        return text[index...].range(of: pattern, options: .regularExpression)?.upperBound ?? index
    }

    /// The statement without the parts that deny an allergen, e.g. "(keine Erdnüsse)" or ", but no peanuts". A
    /// denial runs from its negation word to the next comma, semicolon, period, closing parenthesis or line break.
    /// The text must be diacritic-folded and lowercased.
    static func withoutNegatedParts(_ statement: String) -> String {
        statement.replacingOccurrences(of: negatedPart, with: " ", options: .regularExpression)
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

    /// Negation words in the supported languages up to the end of the denial.
    private static let negatedPart =
        "\\b(keine[nrms]?|kein|ohne|nicht|no|not|without|sans|pas d[e'’]|senza|non|sin|geen|zonder|niet|sem|nao|"
            + "livre de|isento de|fara|bez|nie|uden|uten|utan|ikke|inte|ingen)\\b[^,;.)\\n]*"

    /// Headings that start the ingredient list after a statement, followed by a colon.
    private static let headings = [
        "zutaten:", "ingredients:", "ingredienti:", "ingredientes:", "composition:", "ingredienten:", "samenstelling:",
        "composicao:", "ingrediente:", "skladniki:", "ingredienser:", "innehall:", "icindekiler:", "slozeni:",
        "ingredience:"
    ]

    /// Verbs that close a German or Dutch statement such as "kann Spuren von Milch enthalten".
    private static let closingVerbs = ["enthalten", "erhalten", "bevatten"]

    /// Phrases that start a statement about traces or shared production in the supported languages, without
    /// diacritics and in lowercase.
    private static let traceMarkers = [
        "may contain", "may also contain", "might contain", "can contain", "could contain",
        "traces of", "trace of", "facility that", "facility which",
        "kann ", "spuren von", "enthalt spuren",
        "peut contenir", "peuvent contenir", "traces d", "atelier qui",
        "puo contenere", "potrebbe contenere", "tracce d", "stabilimento che",
        "puede contener", "trazas de",
        "kan ", "bevat mogelijk", "bevat sporen", "sporen van", "bedrijf dat", "fabriek die",
        "pode conter", "podem conter", "vestigios de", "tracos de", "instalacao que", "instalacoes que",
        "estabelecimento que", "fabrica que",
        "poate contine", "urme de", "moze zawierac", "slady", "sladowe ilosci", "spor af", "spor av", "spar av",
        "eser miktarda", "iz miktarda", "muze obsahovat", "stopy "
    ]
}
