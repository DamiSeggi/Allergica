@testable import Allergica
import Testing

struct TextMatchingTests {
    private func matches(_ term: String, in text: String, requireWordStart: Bool = true) -> [String] {
        TextMatching.ranges(of: term, in: text, requireWordStart: requireWordStart).map { String(text[$0]) }
    }

    @Test func matchesAtWordStartIgnoringCaseAndDiacritics() {
        #expect(matches("noisette", in: "Pâte de NOISETTES, noisette") == ["NOISETTE", "noisette"])
        #expect(matches("haselnusse", in: "Haselnüsse") == ["Haselnüsse"])
    }

    @Test func skipsMatchesInsideWordsByDefault() {
        #expect(matches("oat", in: "goat milk, oats") == ["oat"])
    }

    @Test func canMatchInsideWordsOnRequest() {
        #expect(matches("milch", in: "Magermilchpulver", requireWordStart: false) == ["milch"])
    }

    @Test func emptyTermNeverMatches() {
        #expect(matches("", in: "milk").isEmpty)
    }
}
