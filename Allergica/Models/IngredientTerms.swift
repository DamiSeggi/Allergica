import Foundation

/// Words that identify an allergen in free ingredient text, such as the text read from a photo of the packaging.
/// Terms are English, German, French, Italian and Spanish. They are matched at word starts, so "oat" matches "oats"
/// but not "goat"; a term starting with "=" must match a whole word, so "=egg" matches "egg" but not "eggplant";
/// a term starting with "*" also matches inside a word, which German compounds need ("*zwiebel" finds
/// "Röstzwiebeln"). Such a term must not occur in the middle of unrelated words.
nonisolated enum IngredientTerms {
    /// Terms of the allergen itself and of its sub-types, so a selected main allergen covers all of them.
    static func keywords(for allergen: Allergen) -> [String] {
        let own = allergen.keywords + (mainKeywords[allergen.key] ?? [])
        return own + allergen.children.flatMap(keywords(for:))
    }

    /// Phrases that contain a term without containing the allergen, e.g. "cocoa butter" for milk.
    /// They are removed from the text before it is searched for the allergen.
    static func excludedPhrases(for allergen: Allergen) -> [String] {
        (excluded[allergen.key] ?? []) + allergen.excludedPhrases
    }

    /// True when the ingredient text names the allergen or one of its sub-types, apart from the excluded phrases.
    static func text(_ text: String, mentions allergen: Allergen) -> Bool {
        let relevantText = excludedPhrases(for: allergen).reduce(text) { remaining, phrase in
            remaining.replacingOccurrences(of: phrase, with: " ", options: [.caseInsensitive, .diacriticInsensitive])
        }
        return keywords(for: allergen).contains { TextMatching.contains(keyword: $0, in: relevantText) }
    }

    /// Buckwheat contains no gluten, but its names contain the words for wheat: "grano saraceno", "Buchweizen" and
    /// "blé noir".
    private static let buckwheatPhrases = ["grano saraceno", "buchweizen", "blé noir"]

    /// A label claim such as "gluten-free" names the allergen without containing it.
    private static let glutenFreePhrases = [
        "gluten-free", "gluten free", "free from gluten", "free of gluten", "glutenfrei", "gluten frei", "ohne gluten",
        "sans gluten", "senza glutine", "sin gluten", "isento de gluten", "sem gluten"
    ]

    /// Sugars and sweeteners made from starch begin like "malt", but they are not malt and contain no gluten.
    private static let maltDerivativePhrases = ["maltodextr", "maltodestr", "maltoextr", "maltit", "maltos"]

    private static let excluded: [String: [String]] = [
        "milk": [
            "cocoa butter",
            "shea butter",
            "peanut butter",
            "nut butter",
            "butternut",
            "coconut milk",
            "coconut cream",
            "almond milk",
            "oat milk",
            "rice milk",
            "cashew milk",
            "cream of tartar",
            "beurre de cacao",
            "beurre de karité",
            "beurre de cacahuète",
            "lait de coco",
            "lait d'amande",
            "lait d'avoine",
            "lait de riz",
            "lait de soja",
            "burro di cacao",
            "burro di karité",
            "burro di arachidi",
            "burro di mandorle",
            "latte di cocco",
            "latte di mandorla",
            "latte di mandorle",
            "latte di avena",
            "latte d'avena",
            "latte di riso",
            "latte di soia",
            "creme de coco",
            "crème de coco",
            "milchsäure",
            "crème de tartre",
            "cremor tartaro"
        ],
        "gluten": buckwheatPhrases + glutenFreePhrases + maltDerivativePhrases,
        "gluten.wheat": buckwheatPhrases,
        "tree_nuts": [
            "noix de coco",
            "noix de muscade",
            "noce moscata",
            "noce di cocco",
            "noci di cocco"
        ]
    ]
}
