@testable import Allergica
import Foundation
import Testing

/// Word lists for Romanian, Polish, Danish, Norwegian, Swedish, Czech and Turkish.
struct NorthernAndEasternLanguagesTests {
    private let checker = CompatibilityChecker()

    private func mentions(_ key: String, _ text: String) throws -> Bool {
        let allergen = try #require(AllergenCatalog.allergen(forKey: key), "Missing allergen \(key)")
        return IngredientTerms.text(text, mentions: allergen)
    }

    private func product(_ ingredients: String, allergens: [String]? = []) -> Product {
        Product(
            barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: ingredients,
            allergenTags: allergens, traceTags: [], isIngredientsListComplete: true
        )
    }

    // MARK: - Words

    @Test func findsTheAllergenInTheNewLanguages() throws {
        let cases: [(String, [String])] = [
            ("gluten", ["făină de grâu", "mąka pszenna", "żyto", "hvedemel", "hvetemel", "vetemjöl", "rågmjöl",
                        "buğday unu", "çavdar", "pšeničná mouka", "ovesné vločky", "fuldkornshavreflager", "yulaf"]),
            ("eggs", ["ouă", "jaja", "żółtko", "æggeblomme", "eggeplomme", "äggula", "yumurta", "vejce"]),
            ("fish", ["pește", "ryba", "łosoś", "laks", "torsk", "lax", "balık", "ryby", "losos"]),
            ("peanuts", ["arahide", "orzeszki ziemne", "jordnødder", "jordnøtt", "jordnötter", "yer fıstığı",
                         "arašídy"]),
            ("soybeans", ["soia", "lecytyny (z soi)", "sojabønner", "sojabönor", "soya lesitini", "sojový"]),
            ("milk", ["lapte praf", "mleko w proszku", "śmietana", "skummetmælk", "sødmælk", "helmelk",
                      "kondensert melk", "skummetmelkpulver", "skummjölk", "mjölkpulver", "yağsız süttozu",
                      "sütlü çikolata",
                      "máslo",
                      "syrovátka", "peynir"]),
            (
                "tree_nuts",
                ["nuci", "orzechy laskowe", "mąka migdałowa", "nødder", "nøtter", "nötter", "fındık", "ořechy"]
            ),
            ("tree_nuts.almonds", ["migdale", "migdały", "mandler", "badem", "mandle"]),
            ("tree_nuts.hazelnuts", ["alune de pădure", "orzechy laskowe", "hasselnødder", "hasselnötter", "fındık"]),
            ("celery", ["țelină", "seler", "selleri", "kereviz", "celer"]),
            ("mustard", ["muștar", "musztarda", "sennep", "senap", "hardal", "hořčice"]),
            ("sesame", ["susan", "sezam", "sesamfrø", "susam"]),
            ("sulphites", ["dioxid de sulf", "dwutlenek siarki", "svovldioxid", "svaveldioxid", "oxid siřičitý"]),
            ("molluscs", ["scoici", "małże", "blæksprutte", "bläckfisk", "midye", "chobotnice"]),
            ("apple", ["suc de mere", "jabłko", "æble", "eple", "äpple", "elma", "jablko"]),
            ("tomato", ["roșii", "pomidory", "tomater", "tomat", "domates", "rajčata"]),
            ("carrot", ["morcov", "marchewka", "gulerod", "gulrot", "morot", "havuç", "mrkev"]),
            ("potato", ["cartofi", "ziemniaki", "kartofler", "potet", "potatis", "patates", "brambory"]),
            ("garlic", ["usturoi", "czosnek", "hvidløg", "hvitløk", "vitlök", "sarımsak", "česnek"]),
            ("onion", ["ceapă", "cebula", "løg", "løk", "lök", "soğan", "cibule"]),
            ("pork", ["carne de porc", "wieprzowina", "svinekød", "svinekjøtt", "fläskkött", "domuz eti", "vepřové"]),
            (
                "beef",
                ["carne de vită", "wołowina", "oksekød", "oksefedt", "storfekjøtt", "nötkött", "sığır eti", "hovězí"]
            ),
            ("chicken", ["carne de pui", "kurczak", "kylling", "kyckling", "tavuk", "kuřecí"]),
            ("honey", ["miere", "miód", "honning", "lynghonning", "honung", "bal", "včelí med"]),
            ("yeast", ["drojdie", "drożdże", "gær", "gjærekstrakt", "jäst", "maya", "kvasnice"]),
            ("rice", ["orez", "ryż", "ris", "rismel", "pirinç", "rýže"]),
            ("corn", ["porumb", "kukurydza", "majs", "mısır", "kukuřice"]),
            ("flaxseed", ["siemię lniane", "hørfrø", "linfrö", "keten tohumu"]),
            ("chickpeas", ["năut", "ciecierzyca", "kikærter", "kikerter", "kikärtor", "nohut", "cizrna"]),
            ("peas", ["mazăre", "groch", "ærter", "ärtor", "ärtprotein", "bezelye", "hrášek"]),
            ("coconut", ["nucă de cocos", "kokos", "hindistan cevizi"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try mentions(key, text), "\(key): \(text)")
            }
        }
    }

    @Test func similarWordsInTheNewLanguagesDoNotMatch() throws {
        let cases: [(String, [String])] = [
            ("milk", ["unt de cacao", "masło kakaowe", "mælkesyre", "mjölksyra", "kokosmælk", "kokosmjölk",
                      "hindistan cevizi sütü", "kakaové máslo", "kokosové mléko", "kwas mlekowy", "kyselina mléčná",
                      "havremælk", "sojamelk"]),
            ("tree_nuts", ["nucă de cocos", "orzech kokosowy", "orzechy ziemne", "kokosový ořech",
                           "muškátový ořech", "hindistan cevizi", "kokosnød", "muskatnød", "muskotnöt", "jordnød"]),
            ("citrus", ["kwas cytrynowy", "citronsyre", "kyselina citronová"]),
            ("chicken", ["ouă de găină", "ouă de găini", "slepičí vejce", "tavuk yumurtası"]),
            ("potato", ["cartofi dulci", "słodki ziemniak", "søde kartofler", "tatlı patates", "sladké brambory"]),
            ("bell_pepper", ["ardei iute", "papryczka chili"]),
            ("rice", ["ris de veau"]),
            ("yeast", ["ocet kvasný"]),
            ("mushrooms", ["houblon"]),
            ("apple", ["levure mère", "appelsin", "appelsinjuice"]),
            ("onion", ["hvidløg", "hvitløk"]),
            ("fish", ["pesticid", "riboflavin"]),
            ("eggs", ["aggregat", "ægte"]),
            ("peas", ["artificial"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try !mentions(key, text), "\(key): \(text)")
            }
        }
    }

    @Test func glutenFreeClaimsInTheNewLanguagesAreNoMentionOfGluten() throws {
        let claims = ["fără gluten", "bez glutenu", "glutenfri", "glutenfritt", "bez lepku", "gluten içermez",
                      "glutensiz"]
        for claim in claims {
            #expect(try !mentions("gluten", claim), "\(claim)")
        }
    }

    // MARK: - Statements

    @Test func traceStatementsAreRecognizedInTheNewLanguages() {
        let statements: [(String, String)] = [
            ("Kan indeholde spor af mælk.", "mælk"),
            ("Kan inneholde spor av melk.", "melk"),
            ("Kan innehålla spår av mjölk.", "mjölk"),
            ("Poate conține urme de lapte.", "lapte"),
            ("Może zawierać śladowe ilości mleka.", "mleka"),
            ("Může obsahovat stopy mléka.", "mléka"),
            ("Eser miktarda süt içerebilir.", "süt")
        ]
        for (statement, word) in statements {
            let text = IngredientTerms.split("Sugar. " + statement + " Salt.")
            #expect(text.ingredients.contains("sugar"), "\(statement)")
            #expect(text.ingredients.contains("salt"), "\(statement)")
            let folded = word.lowercased().folding(options: .diacriticInsensitive, locale: nil)
            #expect(text.traces.contains(folded), "\(statement)")
            #expect(!text.ingredients.contains(folded), "\(statement)")
        }
    }

    @Test func aDeniedAllergenInATraceStatementIsNoMention() {
        let texts = [
            "Vand, sukker. Kan indeholde spor af soja, men ikke mælk.",
            "Vatten, socker. Kan innehålla spår av soja, men inte mjölk.",
            "Apă, zahăr. Poate conține urme de soia, dar fără lapte."
        ]
        for text in texts {
            #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .ok, "\(text)")
            #expect(checker.evaluate(product(text), selectedKeys: ["soybeans"]).status == .uncertain, "\(text)")
        }
    }

    // MARK: - Rating

    @Test func textsInTheNewLanguagesAreReadable() {
        let texts = [
            "Apă, zahăr, făină de grâu, ulei de palmier, sare, emulgator (lecitină de soia), aromă naturală",
            "Cukier, mąka pszenna, olej palmowy, sól, emulgator (lecytyny sojowe), aromat naturalny",
            "Vand, sukker, hvedemel, palmeolie, salt, emulgator (sojalecithin), naturlig aroma",
            "Vann, sukker, hvetemel, palmeolje, salt, emulgator (soyalecitin), naturlig aroma",
            "Vatten, socker, vetemjöl, palmolja, salt, emulgeringsmedel (sojalecitin), naturlig arom",
            "Voda, cukr, pšeničná mouka, palmový olej, sůl, emulgátor (sójový lecitin), přírodní aroma",
            "Su, şeker, buğday unu, palm yağı, tuz, emülgatör (soya lesitini), doğal aroma"
        ]
        for text in texts {
            #expect(IngredientLanguage.isReadable(text), "\(text)")
        }
    }

    @Test func aTextInTheNewLanguagesIsRatedByItsWords() {
        let danish = "Vand, sukker, hvedemel, palmeolie, salt, skummetmælk, naturlig aroma"
        #expect(checker.evaluate(product(danish), selectedKeys: ["gluten"]).status == .notOK)
        #expect(checker.evaluate(product(danish), selectedKeys: ["milk"]).status == .notOK)
        #expect(checker.evaluate(product(danish), selectedKeys: ["eggs"]).status == .ok)
        let turkish = "Şeker, buğday unu, bitkisel yağ, tuz, yağsız süttozu, emülgatör (soya lesitini), aroma"
        #expect(checker.evaluate(product(turkish), selectedKeys: ["milk"]).status == .notOK)
        #expect(checker.evaluate(product(turkish), selectedKeys: ["eggs"]).status == .ok)
    }
}
