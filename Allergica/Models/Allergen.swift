import Foundation

/// An allergen users can select. Top-level entries are the 14 EU main allergens and the further allergens of
/// `AllergenCatalog.more`; `children` are optional, more specific types (e.g. almonds under tree nuts).
nonisolated struct Allergen: Identifiable, Hashable, Sendable {
    /// Stable key stored in the database, e.g. `tree_nuts` or `tree_nuts.almonds`.
    let key: String
    let name: String
    let detail: String?
    /// Name of the food illustration in the asset catalog, shown next to the name for quick recognition.
    let icon: String?
    /// Alternative search terms, e.g. "dairy" for milk.
    let aliases: [String]
    /// Ingredient-text terms that identify the allergen or sub-type (English, German, French, Spanish, Italian).
    /// Matched at word starts, so "oat" matches "oats" but not "goat". A term starting with "="
    /// must match a whole word, so "=egg" matches "egg" but not "eggplant". A term starting with "*" also matches
    /// inside a word, e.g. "*zwiebel" in "Röstzwiebeln".
    let keywords: [String]
    /// Matching Open Food Facts allergen tag, used by the compatibility check.
    let offTag: String?
    /// Phrases that contain a keyword without containing the allergen, e.g. "cherry tomato" for cherries.
    let excludedPhrases: [String]
    let children: [Allergen]

    var id: String { key }

    init(
        key: String,
        name: String,
        detail: String? = nil,
        icon: String? = nil,
        aliases: [String] = [],
        keywords: [String] = [],
        offTag: String? = nil,
        excludedPhrases: [String] = [],
        children: [Allergen] = []
    ) {
        self.key = key
        self.name = name
        self.detail = detail
        self.icon = icon
        self.aliases = aliases
        self.keywords = keywords
        self.offTag = offTag
        self.excludedPhrases = excludedPhrases
        self.children = children
    }

    /// True if the query matches this allergen's own name, detail or aliases.
    func matchesSelf(_ query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }
        return ([name, detail ?? ""] + aliases).contains {
            $0.range(of: trimmed, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// True if the allergen or any of its sub-types matches the query.
    func matches(_ query: String) -> Bool {
        matchesSelf(query) || children.contains { $0.matchesSelf(query) }
    }

    /// Sub-types to show for a query: all of them if the main allergen matches itself.
    func visibleChildren(for query: String) -> [Allergen] {
        matchesSelf(query) ? children : children.filter { $0.matchesSelf(query) }
    }
}
