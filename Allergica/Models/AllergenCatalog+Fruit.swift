import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let fruitGroup = Group(
        id: "fruit", title: String(localized: "Fruit"),
        aliases: ["Fruit", "Obst", "Fruits", "Frutta", "Früchte", "Frucht", "Frutti"],
        allergens: [
            Allergen(
                key: "apple", name: String(localized: "Apple"),
                icon: "food-red-apple",
                aliases: ["Apple", "Apfel", "Pomme", "Mela", "äpfel", "apples"],
                keywords: ["apple", "apfel", "=pomme", "=pommes", "=mela", "=mele", "manzana"],
                offTag: "en:apple",
                excludedPhrases: [
                    "pomme de terre",
                    "pommes de terre",
                    "pommes frites",
                    "pomme frite",
                    "pommes chips",
                    "pommes duchesse",
                    "pommes noisette",
                    "pommes croquette",
                    "apfelsine",
                    "apfelsaure"
                ]
            ),
            Allergen(
                key: "pear", name: String(localized: "Pear"),
                icon: "food-pear",
                aliases: ["Pear", "Birne", "Poire", "Pera", "birnen"],
                keywords: ["=pear", "=pears", "birne", "poire", "=pera", "=pere"],
                excludedPhrases: ["poireau"]
            ),
            Allergen(
                key: "peach", name: String(localized: "Peach"),
                detail: String(localized: "Including nectarines"),
                icon: "food-peach",
                aliases: ["Peach", "Pfirsich", "Pêche", "Pesca", "nectarine", "nektarine", "nettarina"],
                keywords: [
                    "peach",
                    "nectarine",
                    "pfirsich",
                    "nektarine",
                    "=peche",
                    "=peches",
                    "=pesca",
                    "=pesche",
                    "nettarina",
                    "melocot",
                    "nectarina",
                    "durazno"
                ],
                offTag: "en:peach",
                excludedPhrases: [
                    "peche durable",
                    "peche responsable",
                    "pesca sostenibile",
                    "pesca sostenible",
                    "pesca in "
                ]
            ),
            Allergen(
                key: "cherry", name: String(localized: "Cherry"),
                icon: "food-cherries",
                aliases: ["Cherry", "Kirsche", "Cerise", "Ciliegia", "kirschen"],
                keywords: ["cherry", "cherries", "*kirsch", "cerise", "griotte", "ciliegi", "amaren", "cereza"],
                excludedPhrases: [
                    "cherry tomato",
                    "cherry tomatoes",
                    "cherry-tomaten",
                    "cherrytomaten",
                    "kirschtomate",
                    "tomate cerise",
                    "tomates cerises",
                    "pomodorino ciliegino",
                    "pomodorini ciliegino",
                    "pomodori ciliegino",
                    "tomates cherry"
                ]
            ),
            Allergen(
                key: "strawberry", name: String(localized: "Strawberry"),
                icon: "food-strawberry",
                aliases: ["Strawberry", "Erdbeere", "Fraise", "Fragola", "erdbeeren"],
                keywords: ["strawberr", "erdbeer", "fraise", "fragol", "=fresa", "=fresas"]
            ),
            Allergen(
                key: "kiwi", name: String(localized: "Kiwi"),
                icon: "food-kiwi-fruit",
                aliases: ["Kiwi"],
                keywords: ["kiwi"],
                offTag: "en:kiwi"
            ),
            Allergen(
                key: "banana", name: String(localized: "Banana"),
                icon: "food-banana",
                aliases: ["Banana", "Banane"],
                keywords: ["banana", "banane", "platano", "banano", "plantain"],
                offTag: "en:banana"
            ),
            Allergen(
                key: "citrus", name: String(localized: "Citrus fruits"),
                detail: String(localized: "Orange, lemon, mandarin, grapefruit"),
                icon: "food-tangerine",
                aliases: [
                    "Citrus fruits",
                    "Zitrusfrüchte",
                    "Agrumes",
                    "Agrumi",
                    "orange",
                    "lemon",
                    "zitrone",
                    "citron",
                    "limone",
                    "mandarine",
                    "grapefruit"
                ],
                keywords: [
                    "citrus",
                    "zitrus",
                    "orange",
                    "lemon",
                    "mandarin",
                    "grapefruit",
                    "zitrone",
                    "apfelsine",
                    "pampelmuse",
                    "limette",
                    "citron",
                    "pamplemousse",
                    "clementin",
                    "agrum",
                    "aranc",
                    "limone",
                    "pompelmo",
                    "limon",
                    "naranja",
                    "pomelo",
                    "=citricos",
                    "=lime",
                    "=limes"
                ],
                offTag: "en:orange",
                excludedPhrases: [
                    "zitronensaure",
                    "zitronensaeure",
                    "citronensaure",
                    "lemonade",
                    "lemongrass",
                    "lemon grass",
                    "citronnelle",
                    "citronnade",
                    "limonade",
                    "limonata",
                    "limonada",
                    "slaked lime",
                    "hydrated lime",
                    "quicklime",
                    "lime water",
                    "limewater",
                    "treated with lime"
                ]
            ),
            Allergen(
                key: "melon", name: String(localized: "Melon"),
                detail: String(localized: "Including watermelon"),
                icon: "food-melon",
                aliases: ["Melon", "Melone", "watermelon", "wassermelone", "pastèque", "anguria"],
                keywords: [
                    "melon",
                    "*melone",
                    "wassermelone",
                    "pasteque",
                    "anguria",
                    "cocomero",
                    "sandia",
                    "honeydew",
                    "cantaloupe"
                ]
            ),
            Allergen(
                key: "avocado", name: String(localized: "Avocado"),
                icon: "food-avocado",
                aliases: ["Avocado", "Avocat"],
                keywords: ["avocado", "avocat", "aguacate", "palta"]
            ),
            Allergen(
                key: "mango", name: String(localized: "Mango"),
                icon: "food-mango",
                aliases: ["Mango", "Mangue"],
                keywords: ["mango", "mangue"],
                excludedPhrases: ["mangold", "mangostan", "mangosteen"]
            ),
            Allergen(
                key: "pineapple", name: String(localized: "Pineapple"),
                icon: "food-pineapple",
                aliases: ["Pineapple", "Ananas"],
                keywords: ["pineapple", "ananas", "=pina"]
            )
        ]
    )
}
