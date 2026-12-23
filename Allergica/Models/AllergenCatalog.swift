import Foundation

/// The fixed allergen list: the 14 EU main allergens, with sub-types where useful, followed by further allergens.
nonisolated enum AllergenCatalog {
    /// The 14 EU main allergens.
    static let main: [Allergen] = [
        Allergen(
            key: "gluten", name: String(localized: "Gluten"), detail: String(localized: "Wheat, rye, barley, oats"),
            icon: "food-sheaf-of-rice",
            aliases: [
                "cereals", "coeliac", "celiac", "grain", "getreide", "zöliakie", "céréales", "cœliaque",
                "cereali", "celiachia"
            ], offTag: "en:gluten",
            children: [
                Allergen(
                    key: "gluten.wheat",
                    name: String(localized: "Wheat"),
                    detail: String(localized: "Including spelt and kamut"),
                    aliases: ["spelt", "weizen", "dinkel", "blé", "épeautre", "grano", "frumento", "farro"],
                    keywords: [
                        "wheat",
                        "spelt",
                        "kamut",
                        "*weizen",
                        "=ble",
                        "=bles",
                        "froment",
                        "dinkel",
                        "epeautre",
                        "trigo",
                        "espelta",
                        "frumento",
                        "farro",
                        "grano"
                    ]
                ),
                Allergen(
                    key: "gluten.rye",
                    name: String(localized: "Rye"),
                    aliases: ["roggen", "seigle", "segale"],
                    keywords: ["rye", "roggen", "seigle", "centeno", "segale"]
                ),
                Allergen(
                    key: "gluten.barley",
                    name: String(localized: "Barley"),
                    aliases: ["gerste", "orge", "orzo"], keywords: ["barley", "gerste", "orge", "cebada", "orzo"]
                ),
                Allergen(
                    key: "gluten.oats",
                    name: String(localized: "Oats"),
                    aliases: ["hafer", "avoine", "avena"],
                    keywords: ["oat", "hafer", "avoine", "avena"]
                )
            ]
        ),
        Allergen(
            key: "crustaceans", name: String(localized: "Crustaceans"),
            detail: String(localized: "Shrimp, crab, lobster"), icon: "food-shrimp",
            aliases: [
                "shellfish", "prawn", "krebstiere", "garnele", "krabbe", "hummer", "crustacés", "crevette",
                "crabe", "homard", "crostacei", "gamberi", "granchio", "aragosta"
            ],
            offTag: "en:crustaceans"
        ),
        Allergen(
            key: "eggs",
            name: String(localized: "Eggs"),
            icon: "food-egg",
            aliases: ["egg", "ei", "eier", "œuf", "oeufs", "uova", "uovo"],
            offTag: "en:eggs"
        ),
        Allergen(
            key: "fish",
            name: String(localized: "Fish"),
            icon: "food-fish",
            aliases: ["fisch", "poisson", "pesce"],
            offTag: "en:fish"
        ),
        Allergen(
            key: "peanuts",
            name: String(localized: "Peanuts"),
            icon: "food-peanuts",
            aliases: ["groundnut", "erdnuss", "erdnüsse", "cacahuète", "arachide", "arachidi"],
            offTag: "en:peanuts"
        ),
        Allergen(
            key: "soybeans",
            name: String(localized: "Soy"),
            detail: String(localized: "Soybeans"),
            icon: "food-beans",
            aliases: ["soya", "soja", "sojabohne", "soia"],
            offTag: "en:soybeans"
        ),
        Allergen(
            key: "milk", name: String(localized: "Milk"), detail: String(localized: "Including lactose"),
            icon: "food-glass-of-milk",
            aliases: [
                "dairy", "lactose", "cheese", "butter", "milch", "laktose", "käse", "molke", "lait",
                "fromage", "beurre", "produits laitiers", "latte", "lattosio", "formaggio", "burro", "latticini"
            ],
            offTag: "en:milk"
        ),
        Allergen(
            key: "tree_nuts", name: String(localized: "Tree nuts"),
            detail: String(localized: "Almonds, hazelnuts, walnuts and more"), icon: "food-chestnut",
            aliases: ["nuts", "nüsse", "schalenfrüchte", "noix", "fruits à coque", "frutta a guscio", "noci"],
            offTag: "en:nuts",
            children: [
                Allergen(
                    key: "tree_nuts.almonds",
                    name: String(localized: "Almonds"),
                    aliases: ["mandeln", "amandes", "mandorle"], keywords: [
                        "almond",
                        "mandel",
                        "amande",
                        "almendra",
                        "mandorl"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.hazelnuts",
                    name: String(localized: "Hazelnuts"),
                    aliases: ["haselnüsse", "noisettes", "nocciole"], keywords: [
                        "hazelnut",
                        "haselnu",
                        "noisette",
                        "avellana",
                        "nocciol"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.walnuts",
                    name: String(localized: "Walnuts"),
                    aliases: ["walnüsse", "noix", "noci"],
                    keywords: ["walnut", "walnu", "nogal"]
                ),
                Allergen(
                    key: "tree_nuts.cashews",
                    name: String(localized: "Cashews"),
                    aliases: ["cashewnüsse", "noix de cajou", "anacardi"], keywords: [
                        "cashew",
                        "kaschu",
                        "cajou",
                        "anacardo",
                        "anacardi"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.pecans",
                    name: String(localized: "Pecans"),
                    aliases: ["pekannüsse", "noix de pécan", "noci pecan"],
                    keywords: ["pecan", "pekan"]
                ),
                Allergen(
                    key: "tree_nuts.brazil_nuts",
                    name: String(localized: "Brazil nuts"),
                    aliases: ["paranüsse", "noix du brésil", "noci del brasile"], keywords: [
                        "brazil nut",
                        "paranu",
                        "noix du bresil",
                        "castana de brasil",
                        "noce del brasile",
                        "noci del brasile"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.pistachios",
                    name: String(localized: "Pistachios"),
                    aliases: ["pistazien", "pistaches", "pistacchi"],
                    keywords: ["pistach", "pistazi", "pistacc"]
                ),
                Allergen(key: "tree_nuts.macadamia", name: String(localized: "Macadamia nuts"), keywords: ["macadamia"])
            ]
        ),
        Allergen(
            key: "celery",
            name: String(localized: "Celery"),
            icon: "food-leafy-green",
            aliases: ["sellerie", "céleri", "sedano"],
            offTag: "en:celery"
        ),
        Allergen(
            key: "mustard",
            name: String(localized: "Mustard"),
            icon: "food-jar",
            aliases: ["senf", "moutarde", "senape"],
            offTag: "en:mustard"
        ),
        Allergen(
            key: "sesame",
            name: String(localized: "Sesame"),
            icon: "food-bagel",
            aliases: ["tahini", "sesam", "sésame", "sesamo"],
            offTag: "en:sesame-seeds"
        ),
        Allergen(
            key: "sulphites", name: String(localized: "Sulfites"), detail: String(localized: "Sulfur dioxide"),
            icon: "food-wine-glass",
            aliases: [
                "sulphites", "sulphite", "sulphur dioxide", "wine", "schwefeldioxid", "wein", "dioxyde de soufre",
                "anhydride sulfureux", "vin", "solfiti", "anidride solforosa", "vino"
            ],
            offTag: "en:sulphur-dioxide-and-sulphites"
        ),
        Allergen(
            key: "lupin",
            name: String(localized: "Lupin"),
            icon: "food-cherry-blossom",
            aliases: ["lupine", "lupini", "lupino"],
            offTag: "en:lupin"
        ),
        Allergen(
            key: "molluscs", name: String(localized: "Mollusks"), detail: String(localized: "Mussels, squid, snails"),
            icon: "food-oyster",
            aliases: [
                "mollusc", "shellfish", "oyster", "mussel", "weichtiere", "muscheln", "schnecken", "tintenfisch",
                "mollusques",
                "moules", "huîtres", "escargots", "molluschi", "cozze", "ostriche", "calamari"
            ],
            offTag: "en:molluscs"
        )
    ]

    /// The main allergens followed by the further ones.
    static let all: [Allergen] = main + more

    /// Finds an allergen or sub-type by its stored key.
    static func allergen(forKey key: String) -> Allergen? {
        all.first { $0.key == key } ?? all.lazy.flatMap(\.children).first { $0.key == key }
    }

    /// Human-readable name for a stored key; falls back to the key itself.
    static func displayName(forKey key: String) -> String {
        allergen(forKey: key)?.name ?? key
    }

    /// Words of allergen names that keep their capital letter inside a sentence in every language.
    private static let properNouns: Set<String> = ["Brazil", "Brésil", "Brasile"]

    /// Name for use inside a sentence. German nouns keep their capital letter; other languages
    /// write the name in lowercase, apart from proper nouns.
    static func inlineName(forKey key: String) -> String {
        let name = displayName(forKey: key)
        guard Bundle.main.preferredLocalizations.first != "de" else { return name }
        return name.split(separator: " ", omittingEmptySubsequences: false)
            .map { properNouns.contains(String($0)) ? String($0) : $0.lowercased() }
            .joined(separator: " ")
    }
}
