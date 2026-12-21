import Foundation

/// Text search used by the allergy check.
nonisolated enum TextMatching {
    /// True if the query is empty or contained in one of the fields, ignoring case and diacritics.
    static func matches(_ query: String, in fields: [String?]) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }
        return fields.contains {
            $0?.range(of: trimmed, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// Ranges of `term` in `text`, ignoring case and diacritics. A match must begin at the start
    /// of a word, so "oat" matches "oats" but not "goat".
    static func ranges(of term: String, in text: String) -> [Range<String.Index>] {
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
            if startsWord {
                ranges.append(match)
            }
            searchRange = match.upperBound ..< text.endIndex
        }
        return ranges
    }
}
