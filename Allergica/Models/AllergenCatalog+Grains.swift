import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let grainsGroup = Group(
        id: "grains", title: String(localized: "Grains, seeds and nuts"),
        aliases: [
            "Grains, seeds and nuts",
            "Getreide, Samen und Nüsse",
            "Céréales, graines et noix",
            "Cereali, semi e noci",
            "Getreide",
            "Samen",
            "Nüsse",
            "Grains",
            "Seeds",
            "Nuts",
            "Céréales",
            "Graines",
            "Noix",
            "Cereali",
            "Semi",
            "Noci"
        ],
        allergens: [
            Allergen(
                key: "buckwheat", name: String(localized: "Buckwheat"),
                icon: "food-sheaf-of-rice",
                aliases: ["Buckwheat", "Buchweizen", "Sarrasin", "Grano saraceno", "soba", "pizokel"],
                keywords: [
                    "buckwheat",
                    "buchweizen",
                    "sarrasin",
                    "grano saraceno",
                    "=saraceno",
                    "alforfón",
                    "trigo sarraceno",
                    "soba",
                    "pizokel",
                    "pizzoccheri",
                    "kasha"
                ]
            ),
            Allergen(
                key: "corn", name: String(localized: "Corn"),
                detail: String(localized: "Including corn starch"),
                icon: "food-ear-of-corn",
                aliases: ["Corn", "Mais", "Maïs", "maize", "polenta"],
                keywords: ["corn", "sweetcorn", "maize", "*mais", "polenta", "granturco", "maiz", "popcorn"],
                excludedPhrases: ["corned beef", "cornichon", "corn salad", "cornish", "cornwall", "maison"]
            ),
            Allergen(
                key: "rice", name: String(localized: "Rice"),
                icon: "food-cooked-rice",
                aliases: ["Rice", "Reis", "Riz", "Riso", "arroz"],
                keywords: [
                    "rice",
                    "reis",
                    "*kornreis",
                    "naturreis",
                    "basmatireis",
                    "jasminreis",
                    "risottoreis",
                    "riz",
                    "riso",
                    "arroz"
                ],
                excludedPhrases: ["reisen", "reise", "reisig"]
            ),
            Allergen(
                key: "sunflower_seeds", name: String(localized: "Sunflower seeds"),
                icon: "food-sunflower",
                aliases: [
                    "Sunflower seeds",
                    "Sonnenblumenkerne",
                    "Graines de tournesol",
                    "Semi di girasole",
                    "sunflower",
                    "sonnenblume",
                    "tournesol",
                    "girasole"
                ],
                keywords: ["sunflower", "sonnenblume", "tournesol", "girasol"]
            ),
            Allergen(
                key: "poppy_seeds", name: String(localized: "Poppy seeds"),
                icon: "food-hibiscus",
                aliases: ["Poppy seeds", "Mohn", "Pavot", "Papavero", "mohnsamen"],
                keywords: ["poppy", "mohn", "pavot", "papaver", "amapola"]
            ),
            Allergen(
                key: "flaxseed", name: String(localized: "Flaxseed"),
                icon: "food-seedling",
                aliases: [
                    "Flaxseed",
                    "Leinsamen",
                    "Graines de lin",
                    "Semi di lino",
                    "linseed",
                    "leinsaat",
                    "lin",
                    "lino"
                ],
                keywords: [
                    "flax",
                    "linseed",
                    "leinsamen",
                    "leinsaat",
                    "leinöl",
                    "flachs",
                    "graines de lin",
                    "huile de lin",
                    "semi di lino",
                    "olio di lino",
                    "linaza",
                    "semillas de lino",
                    "=lin",
                    "=lino"
                ]
            ),
            Allergen(
                key: "coconut", name: String(localized: "Coconut"),
                icon: "food-coconut",
                aliases: ["Coconut", "Kokosnuss", "Noix de coco", "Cocco", "kokos", "coco"],
                keywords: [
                    "coconut",
                    "kokos",
                    "noix de coco",
                    "=coco",
                    "=cocco",
                    "noce di cocco",
                    "noci di cocco",
                    "nuez de coco"
                ]
            ),
            Allergen(
                key: "pine_nuts", name: String(localized: "Pine nuts"),
                icon: "food-evergreen-tree",
                aliases: ["Pine nuts", "Pinienkerne", "Pignons de pin", "Pinoli", "pignon"],
                keywords: ["pine nut", "pine kernel", "pinienkern", "pignon", "pignoli", "pinoli", "piñón", "piñones"]
            ),
            Allergen(
                key: "chestnut", name: String(localized: "Chestnut"),
                icon: "food-chestnut",
                aliases: ["Chestnut", "Esskastanie", "Châtaigne", "Castagna", "kastanie", "marron", "maroni"],
                keywords: [
                    "chestnut",
                    "kastanie",
                    "esskastanie",
                    "edelkastanie",
                    "châtaigne",
                    "=marron",
                    "=marrons",
                    "castagn",
                    "castaña"
                ],
                excludedPhrases: ["lino marron", "linaza marron", "azucar marron", "arroz marron", "color marron"]
            )
        ]
    )
}
