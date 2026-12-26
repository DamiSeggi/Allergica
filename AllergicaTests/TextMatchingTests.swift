@testable import Allergica
import Testing

struct TextMatchingTests {
    private func matches(_ term: String, in text: String) -> [String] {
        TextMatching.ranges(of: term, in: text).map { String(text[$0]) }
    }

    @Test func matchesAtWordStartIgnoringCaseAndDiacritics() {
        #expect(matches("noisette", in: "Pâte de NOISETTES, noisette") == ["NOISETTE", "noisette"])
        #expect(matches("haselnusse", in: "Haselnüsse") == ["Haselnüsse"])
    }

    @Test func skipsMatchesInsideWords() {
        #expect(matches("oat", in: "goat milk, oats") == ["oat"])
    }

    @Test func emptyTermNeverMatches() {
        #expect(matches("", in: "milk").isEmpty)
    }

    @Test func productSearchIgnoresCaseAndDiacritics() {
        #expect(TextMatching.matches("nutel", in: ["Nutella", "Ferrero"]))
        #expect(TextMatching.matches("PATE", in: ["Pâté", nil]))
    }

    @Test func productSearchLooksAtEveryField() {
        #expect(TextMatching.matches("ferr", in: ["Nutella", "Ferrero"]))
        #expect(!TextMatching.matches("milka", in: ["Nutella", "Ferrero"]))
        #expect(!TextMatching.matches("milka", in: [nil, nil]))
    }

    @Test func blankProductSearchMatchesEverything() {
        #expect(TextMatching.matches("", in: ["Nutella"]))
        #expect(TextMatching.matches("  ", in: [nil]))
    }

    @Test func keywordWithEqualsSignMustBeAWholeWord() {
        #expect(TextMatching.contains(keyword: "=egg", in: "egg, sugar"))
        #expect(TextMatching.contains(keyword: "=egg", in: "sugar and egg"))
        #expect(!TextMatching.contains(keyword: "=egg", in: "eggplant"))
        #expect(TextMatching.contains(keyword: "egg", in: "eggplant"))
    }

    @Test func keywordWithAsteriskAlsoMatchesInsideAWord() {
        #expect(TextMatching.contains(keyword: "*zwiebel", in: "Röstzwiebeln"))
        #expect(TextMatching.contains(keyword: "*zwiebel", in: "Zwiebel, Salz"))
        #expect(!TextMatching.contains(keyword: "zwiebel", in: "Röstzwiebeln"))
        #expect(!TextMatching.contains(keyword: "*zwiebel", in: "Karotten"))
    }

    @Test func searchInFoldedTextFindsWhatTheOptionSearchFinds() {
        let keywords = ["oat", "=egg", "*zwiebel", "maïs", "=ble", "cocoa butter", "æble", "straße", "okse", "=", "*"]
        let texts = [
            "Oats, goat", "egg, eggplant", "Röstzwiebeln", "MAIS", "maïs", "blé noir", "ble, bles", "Cocoa Butter",
            "Æble", "aeble", "Strasse", "Straße", "oksekød", "kokosmelk", "", "x"
        ]
        for keyword in keywords {
            for text in texts {
                let folded = TextMatching.containsFolded(
                    keyword: TextMatching.foldedKeyword(keyword), in: TextMatching.folded(text)
                )
                #expect(folded == TextMatching.contains(keyword: keyword, in: text), "\(keyword) in \(text)")
            }
        }
    }
}
