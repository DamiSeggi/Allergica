import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let vegetablesGroup = Group(
        id: "vegetables", title: String(localized: "Vegetables and herbs"),
        aliases: [
            "Vegetables and herbs",
            "Gemüse und Kräuter",
            "Légumes et herbes",
            "Verdure ed erbe",
            "Gemüse",
            "Kräuter",
            "Gemuese",
            "Vegetables",
            "Herbs",
            "Légumes",
            "Herbes",
            "Verdure",
            "Erbe"
        ],
        allergens: [
            Allergen(
                key: "tomato", name: String(localized: "Tomato"),
                icon: "food-tomato",
                aliases: ["Tomato", "Tomate", "Pomodoro", "tomaten", "ketchup"],
                keywords: ["tomato", "tomate", "pomodor", "ketchup", "passata"]
            ),
            Allergen(
                key: "carrot", name: String(localized: "Carrot"),
                icon: "food-carrot",
                aliases: ["Carrot", "Karotte", "Carotte", "Carota", "rüebli", "möhre", "karotten"],
                keywords: [
                    "carrot",
                    "karotte",
                    "möhre",
                    "mohrrübe",
                    "rüebli",
                    "rübli",
                    "gelbe rübe",
                    "carotte",
                    "=carota",
                    "=carote",
                    "zanahoria"
                ],
                excludedPhrases: ["mohrenkopf", "mohrenköpfe"]
            ),
            Allergen(
                key: "potato", name: String(localized: "Potato"),
                icon: "food-potato",
                aliases: [
                    "Potato",
                    "Kartoffel",
                    "Pomme de terre",
                    "Patata",
                    "erdapfel",
                    "härdöpfel",
                    "kartoffeln",
                    "patate"
                ],
                keywords: [
                    "potato",
                    "kartoffel",
                    "erdapfel",
                    "härdöpfel",
                    "härdapfel",
                    "pomme de terre",
                    "pommes de terre",
                    "patat"
                ]
            ),
            Allergen(
                key: "garlic", name: String(localized: "Garlic"),
                icon: "food-garlic",
                aliases: ["Garlic", "Knoblauch", "Ail", "Aglio"],
                keywords: ["garlic", "knoblauch", "knobli", "=ail", "=aglio", "=agli", "=ajo", "=ajos"]
            ),
            Allergen(
                key: "onion", name: String(localized: "Onion"),
                detail: String(localized: "Including shallots"),
                icon: "food-onion",
                aliases: ["Onion", "Zwiebel", "Oignon", "Cipolla", "schalotte", "échalote", "shallot", "scalogno"],
                keywords: [
                    "onion",
                    "*zwiebel",
                    "oignon",
                    "cipoll",
                    "cebolla",
                    "shallot",
                    "scallion",
                    "schalotte",
                    "échalote",
                    "scalogn",
                    "chalote"
                ]
            ),
            Allergen(
                key: "bell_pepper", name: String(localized: "Bell pepper"),
                detail: String(localized: "Including paprika"),
                icon: "food-bell-pepper",
                aliases: ["Bell pepper", "Paprika", "Poivron", "Peperone", "peperoni"],
                keywords: ["paprika", "bell pepper", "peperoni", "poivron", "peperone", "pimiento", "pimentón"]
            ),
            Allergen(
                key: "coriander", name: String(localized: "Coriander"),
                icon: "food-herb",
                aliases: ["Coriander", "Koriander", "Coriandre", "Coriandolo", "cilantro"],
                keywords: ["coriander", "koriander", "coriandre", "coriandolo", "cilantro", "culantro"]
            )
        ]
    )
}
