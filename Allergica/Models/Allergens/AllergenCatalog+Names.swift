import Foundation

/// Lookup of allergens by their stored key and the names shown for them.
nonisolated extension AllergenCatalog {
    /// Finds an allergen or sub-type by its stored key.
    static func allergen(forKey key: String) -> Allergen? {
        all.first { $0.key == key } ?? all.lazy.flatMap(\.children).first { $0.key == key }
    }

    /// Human-readable name for a stored key; falls back to the key itself.
    static func displayName(forKey key: String) -> String {
        allergen(forKey: key)?.name ?? key
    }

    /// Words of allergen names that keep their capital letter inside a sentence in every language.
    private static let properNouns: Set<String> = ["Brazil", "Brésil", "Brasile"]

    /// Name for use inside a sentence. German nouns keep their capital letter; other languages
    /// write the name in lowercase, apart from proper nouns.
    static func inlineName(forKey key: String) -> String {
        let name = displayName(forKey: key)
        guard Bundle.main.preferredLocalizations.first != "de" else { return name }
        return name.split(separator: " ", omittingEmptySubsequences: false)
            .map { properNouns.contains(String($0)) ? String($0) : $0.lowercased() }
            .joined(separator: " ")
    }
}
