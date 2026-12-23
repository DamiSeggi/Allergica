import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let legumesGroup = Group(
        id: "legumes", title: String(localized: "Legumes"),
        aliases: ["Legumes", "Hülsenfrüchte", "Légumineuses", "Legumi", "Pulses"],
        allergens: [
            Allergen(
                key: "peas", name: String(localized: "Peas"),
                icon: "food-pea-pod",
                aliases: ["Peas", "Erbsen", "Pois", "Piselli", "petits pois", "erbse"],
                keywords: [
                    "=pea",
                    "=peas",
                    "erbse",
                    "petit pois",
                    "petits pois",
                    "=pois",
                    "pisell",
                    "guisante",
                    "arveja",
                    "chícharo"
                ],
                excludedPhrases: ["pois chiche"]
            ),
            Allergen(
                key: "chickpeas", name: String(localized: "Chickpeas"),
                icon: "food-falafel",
                aliases: ["Chickpeas", "Kichererbsen", "Pois chiches", "Ceci", "hummus", "falafel"],
                keywords: [
                    "chickpea",
                    "chick pea",
                    "garbanzo",
                    "kichererbse",
                    "pois chiche",
                    "=ceci",
                    "=cece",
                    "hummus",
                    "houmous",
                    "hommos",
                    "falafel"
                ]
            ),
            Allergen(
                key: "lentils", name: String(localized: "Lentils"),
                icon: "food-beans",
                aliases: ["Lentils", "Linsen", "Lentilles", "Lenticchie", "lentille", "lenticchia"],
                keywords: ["lentil", "linse", "lenticchi", "lenteja"],
                excludedPhrases: ["linseed"]
            ),
            Allergen(
                key: "beans", name: String(localized: "Beans"),
                detail: String(localized: "Garden, kidney and broad beans"),
                icon: "food-beans",
                aliases: ["Beans", "Bohnen", "Haricots", "Fagioli", "fève", "fave", "kidneybohnen", "judías"],
                keywords: [
                    "=bean",
                    "=beans",
                    "*bohne",
                    "haricot",
                    "fagiol",
                    "judía",
                    "alubia",
                    "frijol",
                    "=feve",
                    "=feves",
                    "=fava",
                    "=fave",
                    "=haba",
                    "=habas"
                ],
                excludedPhrases: [
                    "coffee bean",
                    "cocoa bean",
                    "cacao bean",
                    "vanilla bean",
                    "tonka bean",
                    "locust bean",
                    "kakaobohne",
                    "kaffeebohne",
                    "vanillebohne",
                    "tonkabohne",
                    "sojabohne",
                    "soy bean",
                    "soya bean",
                    "jelly bean",
                    "bohnenkraut",
                    "feve de cacao",
                    "feves de cacao",
                    "feve tonka",
                    "fave di cacao",
                    "fava tonka",
                    "habas de cacao"
                ]
            )
        ]
    )
}
