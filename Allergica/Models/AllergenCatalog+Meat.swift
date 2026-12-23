import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let meatGroup = Group(
        id: "meat", title: String(localized: "Meat"),
        aliases: ["Meat", "Fleisch", "Viande", "Carne"],
        allergens: [
            Allergen(
                key: "beef", name: String(localized: "Beef"),
                detail: String(localized: "Including veal"),
                icon: "food-cut-of-meat",
                aliases: ["Beef", "Rindfleisch", "Bœuf", "Manzo", "rind", "boeuf", "vitello"],
                keywords: [
                    "beef",
                    "rinder",
                    "rindfleisch",
                    "rindsfleisch",
                    "=rind",
                    "=rinds",
                    "boeuf",
                    "bœuf",
                    "bovin",
                    "manzo",
                    "vitello",
                    "veau",
                    "veal",
                    "kalb",
                    "ternera",
                    "vacuno",
                    "carne de vaca"
                ],
                offTag: "en:beef"
            ),
            Allergen(
                key: "pork", name: String(localized: "Pork"),
                detail: String(localized: "Including ham and bacon"),
                icon: "food-pig",
                aliases: ["Pork", "Schweinefleisch", "Porc", "Maiale", "schwein", "schinken", "speck"],
                keywords: [
                    "pork",
                    "schwein",
                    "=ham",
                    "bacon",
                    "*speck",
                    "schinken",
                    "=lard",
                    "lardon",
                    "lardo",
                    "porc",
                    "maiale",
                    "suin",
                    "cerdo",
                    "cochinillo",
                    "jambon",
                    "prosciutto",
                    "pancetta",
                    "jamón",
                    "tocino",
                    "panceta",
                    "guanciale"
                ],
                offTag: "en:pork",
                excludedPhrases: ["porcini", "porcino"]
            ),
            Allergen(
                key: "chicken", name: String(localized: "Chicken"),
                detail: String(localized: "Including poultry"),
                icon: "food-poultry-leg",
                aliases: ["Chicken", "Huhn", "Poulet", "Pollo", "hähnchen", "geflügel"],
                keywords: [
                    "chicken",
                    "huhn",
                    "hähnchen",
                    "hühner",
                    "poulet",
                    "poule",
                    "pollo",
                    "gallina",
                    "pollame",
                    "poultry",
                    "geflügel",
                    "volaille"
                ],
                offTag: "en:chicken",
                excludedPhrases: [
                    "hühnerei",
                    "oeufs de poule",
                    "œufs de poule",
                    "oeuf de poule",
                    "œuf de poule",
                    "oeufs de poules",
                    "œufs de poules",
                    "uova di gallina",
                    "uovo di gallina",
                    "huevos de gallina",
                    "huevo de gallina",
                    "pollock",
                    "pollack"
                ]
            ),
            Allergen(
                key: "turkey", name: String(localized: "Turkey"),
                icon: "food-turkey",
                aliases: ["Turkey", "Pute", "Dinde", "Tacchino", "truthahn"],
                keywords: ["turkey", "pute", "truthahn", "dinde", "tacchino", "=pavo"],
                excludedPhrases: [
                    "made in turkey",
                    "product of turkey",
                    "produce of turkey",
                    "packed in turkey",
                    "from turkey"
                ]
            ),
            Allergen(
                key: "lamb", name: String(localized: "Lamb"),
                detail: String(localized: "Including mutton"),
                icon: "food-ewe",
                aliases: ["Lamb", "Lamm", "Agneau", "Agnello", "hammel", "mutton", "mouton"],
                keywords: ["lamb", "lamm", "agneau", "agnello", "cordero", "mutton", "hammel", "mouton", "montone"],
                excludedPhrases: ["lambrusco", "lambertsnuss", "lambertnuss"]
            )
        ]
    )
}
