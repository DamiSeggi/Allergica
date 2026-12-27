import Foundation

/// Chooses the ingredient text a product is rated by. Open Food Facts keeps the text as printed on the packaging
/// and, for some products, translations into other languages. When the printed text is in a language the allergen
/// word lists can not read, a translation that they can read replaces it.
nonisolated enum IngredientTextSelection {
    /// A translation needs at least this share of the ingredients of the printed text, so a short or partial
    /// translation, which could leave out an allergen, does not replace it.
    private static let minimumPartsShare = 0.7

    /// The printed text if the word lists can read it. Otherwise the first translation, in the given order, that
    /// differs from the printed text, is in a readable language and has about as many ingredients; the printed text
    /// if there is none.
    static func choose(printed: String?, translations: [String?]) -> String? {
        guard let printed, !IngredientLanguage.isReadable(printed) else { return printed }
        let printedParts = parts(of: printed)
        let candidate = translations.lazy.compactMap(\.self).first { translation in
            translation != printed
                && IngredientLanguage.isReadable(translation)
                && Double(parts(of: translation)) >= minimumPartsShare * Double(printedParts)
        }
        return candidate ?? printed
    }

    /// The number of ingredients, counted by the separators between them.
    private static func parts(of text: String) -> Int {
        text.filter { $0 == "," || $0 == ";" }.count + 1
    }
}
