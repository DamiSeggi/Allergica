import Foundation

/// Words that identify an allergen in free ingredient text, such as the text read from a photo of the packaging.
/// Terms are English, German, French, Italian and Spanish. They are matched at word starts, so "oat" matches "oats"
/// but not "goat"; a term starting with "=" must match a whole word, so "=egg" matches "egg" but not "eggplant".
nonisolated enum IngredientTerms {
    /// Terms of the allergen itself and of its sub-types, so a selected main allergen covers all of them.
    static func keywords(for allergen: Allergen) -> [String] {
        let own = allergen.keywords + (mainKeywords[allergen.key] ?? [])
        return own + allergen.children.flatMap(keywords(for:))
    }

    /// Phrases that contain a term without containing the allergen, e.g. "cocoa butter" for milk.
    /// They are removed from the text before it is searched for the allergen.
    static func excludedPhrases(for allergen: Allergen) -> [String] {
        excluded[allergen.key] ?? []
    }

    /// Buckwheat contains no gluten, but "grano saraceno" starts with the Italian word for wheat.
    private static let buckwheatPhrases = ["grano saraceno"]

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
            "crème de coco"
        ],
        "gluten": buckwheatPhrases,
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
