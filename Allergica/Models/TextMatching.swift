import Foundation

/// Text search shared by the allergy check and the ingredient highlighting.
nonisolated enum TextMatching {
    /// Ranges of `term` in `text`, ignoring case and diacritics. With `requireWordStart`, a match
    /// must begin at the start of a word, so "oat" matches "oats" but not "goat".
    static func ranges(of term: String, in text: String, requireWordStart: Bool = true) -> [Range<String.Index>] {
        guard !term.isEmpty else { return [] }
        var ranges: [Range<String.Index>] = []
        var searchRange = text.startIndex ..< text.endIndex
        while let match = text.range(
            of: term,
            options: [.caseInsensitive, .diacriticInsensitive],
            range: searchRange
        ) {
            let startsWord = match.lowerBound == text.startIndex
                || !text[text.index(before: match.lowerBound)].isLetter
            if startsWord || !requireWordStart {
                ranges.append(match)
            }
            searchRange = match.upperBound ..< text.endIndex
        }
        return ranges
    }
}
