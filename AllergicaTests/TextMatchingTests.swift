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
}
