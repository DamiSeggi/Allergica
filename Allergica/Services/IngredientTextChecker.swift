import Foundation

/// Rates free ingredient text, e.g. read from a photo of the packaging, against the user's allergens.
///
/// Safety rules:
/// - A term of a selected allergen in the text is `notOK`.
/// - Text can never be rated `ok`: a word may have been misread or missed, so without a match the result
///   is `uncertain`.
nonisolated struct IngredientTextChecker: Sendable {
    func evaluate(text: String, selectedKeys: Set<String>) -> CompatibilityResult {
        var reasons: [CompatibilityResult.Reason] = []

        for allergen in AllergenCatalog.all {
            if selectedKeys.contains(allergen.key) {
                if Self.mentions(allergen, in: text) {
                    reasons.append(.contains(allergenKey: allergen.key))
                }
            } else {
                let mentioned = allergen.children
                    .filter { selectedKeys.contains($0.key) && Self.mentions($0, in: text) }
                reasons.append(contentsOf: mentioned.map { .contains(allergenKey: $0.key) })
            }
        }

        let status: CompatibilityStatus = reasons.isEmpty ? .uncertain : .notOK
        reasons.insert(.readFromPhoto, at: 0)
        return CompatibilityResult(status: status, reasons: reasons)
    }

    private static func mentions(_ allergen: Allergen, in text: String) -> Bool {
        let relevantText = IngredientTerms.excludedPhrases(for: allergen).reduce(text) { remaining, phrase in
            remaining.replacingOccurrences(of: phrase, with: " ", options: [.caseInsensitive, .diacriticInsensitive])
        }
        return IngredientTerms.keywords(for: allergen).contains { TextMatching.contains(keyword: $0, in: relevantText) }
    }
}
