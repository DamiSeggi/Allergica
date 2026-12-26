import Foundation

nonisolated extension AllergenCatalog {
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
                        "grano",
                        "tarwe",
                        "griesmeel",
                        "durum",
                        "=bloem",
                        "grâu",
                        "pszen",
                        "hvede",
                        "hvete",
                        "vete",
                        "buğday",
                        "pšeni",
                        "bulgur",
                        "irmik",
                        "krupic",
                        "semulje",
                        "kasza manna"
                    ]
                ),
                Allergen(
                    key: "gluten.rye",
                    name: String(localized: "Rye"),
                    aliases: ["roggen", "seigle", "segale"],
                    keywords: [
                        "rye",
                        "seigle",
                        "centeno",
                        "segale",
                        "rogge",
                        "centeio",
                        "secară",
                        "=żyto",
                        "żytni",
                        "=rug",
                        "rugmel",
                        "rugbrød",
                        "=råg",
                        "rågmjöl",
                        "rågflingor",
                        "rågbröd",
                        "çavdar",
                        "=žito",
                        "žitn"
                    ]
                ),
                Allergen(
                    key: "gluten.barley",
                    name: String(localized: "Barley"),
                    aliases: ["gerste", "orge", "orzo"], keywords: [
                        "barley",
                        "orge",
                        "cebada",
                        "orzo",
                        "gerst",
                        "cevada",
                        "=orz",
                        "jęczm",
                        "=byg",
                        "bygmalt",
                        "bygmel",
                        "bygflager",
                        "bygg",
                        "arpa",
                        "ječm"
                    ]
                ),
                Allergen(
                    key: "gluten.oats",
                    name: String(localized: "Oats"),
                    aliases: ["hafer", "avoine", "avena"],
                    keywords: [
                        "oat",
                        "hafer",
                        "avoine",
                        "avena",
                        "haver",
                        "aveia",
                        "ovăz",
                        "owies",
                        "owsa",
                        "owsian",
                        "havre",
                        "yulaf",
                        "=oves",
                        "ovesn"
                    ]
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
            keywords: ["*mælk", "*melk", "*mjölk", "süttoz"],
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
                        "mandorl",
                        "amendoa",
                        "migdal",
                        "mandl",
                        "badem",
                        "migdał"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.hazelnuts",
                    name: String(localized: "Hazelnuts"),
                    aliases: ["haselnüsse", "noisettes", "nocciole"], keywords: [
                        "haselnu",
                        "noisette",
                        "avellana",
                        "nocciol",
                        "hazeln",
                        "avela",
                        "alune de pădure",
                        "laskow",
                        "hasselnød",
                        "hasselnøtt",
                        "hasselnöt",
                        "fındık",
                        "findik",
                        "lískov"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.walnuts",
                    name: String(localized: "Walnuts"),
                    aliases: ["walnüsse", "noix", "noci"],
                    keywords: [
                        "walnut",
                        "walnu",
                        "nogal",
                        "walno",
                        "=noz",
                        "=nozes",
                        "noz comum",
                        "valn",
                        "orzech włoski",
                        "orzechy włoskie",
                        "orzechów włoskich",
                        "vlašsk",
                        "ceviz"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.cashews",
                    name: String(localized: "Cashews"),
                    aliases: ["cashewnüsse", "noix de cajou", "anacardi"], keywords: [
                        "cashew",
                        "kaschu",
                        "cajou",
                        "anacardo",
                        "anacardi",
                        "caju",
                        "castanha de caju",
                        "nerkowc",
                        "nerkowiec",
                        "kešu",
                        "=kaju",
                        "kaju fıstığı",
                        "kaju fistigi"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.pecans",
                    name: String(localized: "Pecans"),
                    aliases: ["pekannüsse", "noix de pécan", "noci pecan"],
                    keywords: ["pecan", "pekan", "noz-pecan"]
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
                        "noci del brasile",
                        "paranoot",
                        "castanha do para",
                        "castanha-do-para",
                        "castanha do brasil",
                        "paranød",
                        "paranøtt",
                        "paranöt",
                        "orzech brazylijski",
                        "orzechy brazylijskie",
                        "nuci brazilien",
                        "nucă brazilian",
                        "para ořech",
                        "brezilya cevizi"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.pistachios",
                    name: String(localized: "Pistachios"),
                    aliases: ["pistazien", "pistaches", "pistacchi"],
                    keywords: [
                        "pistazi",
                        "fistic",
                        "pistac",
                        "pistas",
                        "pistag",
                        "antep fıstığı",
                        "antep fistigi"
                    ]
                ),
                Allergen(
                    key: "tree_nuts.macadamia",
                    name: String(localized: "Macadamia nuts"),
                    keywords: ["macadamia", "makadam", "makademya"]
                )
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
            offTag: "en:molluscs",
            excludedPhrases: ["oesterzwam", "cogumelo ostra", "cogumelos ostra"]
        )
    ]
}
