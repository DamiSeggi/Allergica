import Foundation

/// The fixed allergen list: the 14 EU main allergens, with sub-types where useful.
nonisolated enum AllergenCatalog {
    static let all: [Allergen] = [
        Allergen(
            key: "gluten", name: "Gluten", detail: "Wheat, rye, barley, oats", icon: "🌾",
            aliases: ["cereals", "coeliac", "celiac", "grain"], offTag: "en:gluten",
            children: [
                Allergen(
                    key: "gluten.wheat",
                    name: "Wheat",
                    detail: "Including spelt and kamut",
                    aliases: ["spelt"],
                    keywords: [
                        "wheat",
                        "spelt",
                        "kamut",
                        "weizen",
                        "dinkel",
                        "epeautre",
                        "trigo",
                        "espelta",
                        "frumento",
                        "farro"
                    ]
                ),
                Allergen(key: "gluten.rye", name: "Rye", keywords: ["rye", "roggen", "seigle", "centeno", "segale"]),
                Allergen(
                    key: "gluten.barley",
                    name: "Barley",
                    keywords: ["barley", "gerste", "orge", "cebada", "orzo"]
                ),
                Allergen(key: "gluten.oats", name: "Oats", keywords: ["oat", "hafer", "avoine", "avena"])
            ]
        ),
        Allergen(
            key: "crustaceans", name: "Crustaceans", detail: "Shrimp, crab, lobster", icon: "🦐",
            aliases: ["shellfish", "prawn"], offTag: "en:crustaceans"
        ),
        Allergen(key: "eggs", name: "Eggs", icon: "🥚", aliases: ["egg"], offTag: "en:eggs"),
        Allergen(key: "fish", name: "Fish", icon: "🐟", offTag: "en:fish"),
        Allergen(key: "peanuts", name: "Peanuts", icon: "🥜", aliases: ["groundnut"], offTag: "en:peanuts"),
        Allergen(key: "soybeans", name: "Soy", detail: "Soybeans", icon: "🫘", aliases: ["soya"], offTag: "en:soybeans"),
        Allergen(
            key: "milk", name: "Milk", detail: "Including lactose", icon: "🥛",
            aliases: ["dairy", "lactose", "cheese", "butter"], offTag: "en:milk"
        ),
        Allergen(
            key: "tree_nuts", name: "Tree nuts", detail: "Almonds, hazelnuts, walnuts and more", icon: "🌰",
            aliases: ["nuts"], offTag: "en:nuts",
            children: [
                Allergen(
                    key: "tree_nuts.almonds",
                    name: "Almonds",
                    keywords: ["almond", "mandel", "amande", "almendra", "mandorla"]
                ),
                Allergen(
                    key: "tree_nuts.hazelnuts",
                    name: "Hazelnuts",
                    keywords: ["hazelnut", "haselnu", "noisette", "avellana", "nocciol"]
                ),
                Allergen(key: "tree_nuts.walnuts", name: "Walnuts", keywords: ["walnut", "walnu", "nogal"]),
                Allergen(
                    key: "tree_nuts.cashews",
                    name: "Cashews",
                    keywords: ["cashew", "kaschu", "cajou", "anacardo", "anacardi"]
                ),
                Allergen(key: "tree_nuts.pecans", name: "Pecans", keywords: ["pecan", "pekan"]),
                Allergen(
                    key: "tree_nuts.brazil_nuts",
                    name: "Brazil nuts",
                    keywords: ["brazil nut", "paranu", "noix du bresil", "castana de brasil", "noce del brasile"]
                ),
                Allergen(key: "tree_nuts.pistachios", name: "Pistachios", keywords: ["pistach", "pistazi"]),
                Allergen(key: "tree_nuts.macadamia", name: "Macadamia", keywords: ["macadamia"])
            ]
        ),
        Allergen(key: "celery", name: "Celery", icon: "🥬", offTag: "en:celery"),
        Allergen(key: "mustard", name: "Mustard", icon: "🫙", offTag: "en:mustard"),
        Allergen(key: "sesame", name: "Sesame", icon: "🥯", aliases: ["tahini"], offTag: "en:sesame-seeds"),
        Allergen(
            key: "sulphites", name: "Sulphites", detail: "Sulphur dioxide", icon: "🍷",
            aliases: ["sulfites", "sulfur dioxide", "wine"], offTag: "en:sulphur-dioxide-and-sulphites"
        ),
        Allergen(key: "lupin", name: "Lupin", icon: "🌸", aliases: ["lupine"], offTag: "en:lupin"),
        Allergen(
            key: "molluscs", name: "Molluscs", detail: "Mussels, squid, snails", icon: "🦪",
            aliases: ["shellfish", "oyster", "mussel"], offTag: "en:molluscs"
        )
    ]

    /// Finds a main allergen or sub-type by its stored key.
    static func allergen(forKey key: String) -> Allergen? {
        all.first { $0.key == key } ?? all.lazy.flatMap(\.children).first { $0.key == key }
    }

    /// Human-readable name for a stored key; falls back to the key itself.
    static func displayName(forKey key: String) -> String {
        allergen(forKey: key)?.name ?? key
    }
}
