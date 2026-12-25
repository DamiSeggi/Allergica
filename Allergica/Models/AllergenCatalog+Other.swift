import Foundation

/// Allergens beyond the 14 EU main allergens, in groups. They are found by their Open Food Facts tag (where
/// one exists) or by their keywords in the ingredient text.
nonisolated extension AllergenCatalog {
    static let otherGroup = Group(
        id: "other", title: String(localized: "Other"),
        aliases: ["Other", "Weitere", "Autres", "Altro", "Sonstiges"],
        allergens: [
            Allergen(
                key: "gelatin", name: String(localized: "Gelatin"),
                icon: "food-custard",
                aliases: ["Gelatin", "Gelatine", "Gélatine", "Gelatina"],
                keywords: ["gelatin", "*gelatine", "=e441"],
                offTag: "en:gelatin",
                excludedPhrases: ["gelatinized", "gelatinised", "gelatinisiert", "gelatinise", "gelatinizzat"]
            ),
            Allergen(
                key: "honey", name: String(localized: "Honey"),
                icon: "food-honey-pot",
                aliases: ["Honey", "Honig", "Miel", "Miele"],
                keywords: ["honey", "*honig", "miel", "bienenhonig", "blütenhonig", "waldhonig"],
                excludedPhrases: ["honeydew", "honigmelone"]
            ),
            Allergen(
                key: "yeast", name: String(localized: "Yeast"),
                icon: "food-bread",
                aliases: ["Yeast", "Hefe", "Levure", "Lievito", "hefeextrakt"],
                keywords: ["yeast", "hefe", "levure", "lievito", "levadura", "backhefe", "bierhefe"],
                excludedPhrases: ["levure chimique", "lievito chimico", "levadura quimica"]
            ),
            Allergen(
                key: "cocoa", name: String(localized: "Cocoa"),
                detail: String(localized: "Including chocolate"),
                icon: "food-chocolate-bar",
                aliases: ["Cocoa", "Kakao", "Cacao", "chocolate", "schokolade", "chocolat", "cioccolato"],
                keywords: ["cocoa", "cacao", "kakao", "choc", "schoko", "cioccol"]
            ),
            Allergen(
                key: "mushrooms", name: String(localized: "Mushrooms"),
                icon: "food-mushroom",
                aliases: ["Mushrooms", "Pilze", "Champignons", "Funghi", "champignon"],
                keywords: [
                    "mushroom",
                    "pilz",
                    "steinpilz",
                    "pfifferling",
                    "eierschwamm",
                    "shiitake",
                    "champignon",
                    "funghi",
                    "fungo",
                    "champiñón",
                    "=seta",
                    "=setas",
                    "hongo",
                    "=cepe",
                    "=cepes",
                    "girolle",
                    "morille",
                    "bolet",
                    "lion's mane",
                    "lion’s mane"
                ]
            )
        ]
    )
}
