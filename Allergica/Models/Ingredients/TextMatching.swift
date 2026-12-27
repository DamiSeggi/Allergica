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

    /// True if the keyword occurs in the text, ignoring case and diacritics. A keyword matches at the start
    /// of a word; one that starts with "=" must also end at the end of a word, and one that starts with "*" may
    /// also occur inside a word, so "*zwiebel" matches "Röstzwiebeln".
    static func contains(keyword: String, in text: String) -> Bool {
        if keyword.hasPrefix("*") {
            return text
                .range(of: String(keyword.dropFirst()), options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        let isWholeWord = keyword.hasPrefix("=")
        let term = isWholeWord ? String(keyword.dropFirst()) : keyword
        return ranges(of: term, in: text).contains { range in
            !isWholeWord || range.upperBound == text.endIndex || !text[range.upperBound].isLetter
        }
    }

    /// The text without case and diacritics. Searching a folded text for folded terms is much faster than
    /// searching with the options each time, which matters because a check searches for hundreds of terms.
    static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// A keyword without case and diacritics; its "=" or "*" marker stays.
    static func foldedKeyword(_ keyword: String) -> String {
        guard let marker = keyword.first, marker == "=" || marker == "*" else { return folded(keyword) }
        return String(marker) + folded(String(keyword.dropFirst()))
    }

    /// `contains(keyword:in:)` for a keyword and a text that are both folded.
    static func containsFolded(keyword: String, in text: String) -> Bool {
        let isInsideWord = keyword.hasPrefix("*")
        let isWholeWord = keyword.hasPrefix("=")
        let term = isInsideWord || isWholeWord ? String(keyword.dropFirst()) : keyword
        guard !term.isEmpty else { return false }
        var searchRange = text.startIndex ..< text.endIndex
        while let match = text.range(of: term, range: searchRange) {
            if isInsideWord {
                return true
            }
            let startsWord = match.lowerBound == text.startIndex
                || !text[text.index(before: match.lowerBound)].isLetter
            let endsWord = !isWholeWord || match.upperBound == text.endIndex || !text[match.upperBound].isLetter
            if startsWord, endsWord {
                return true
            }
            searchRange = match.upperBound ..< text.endIndex
        }
        return false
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
