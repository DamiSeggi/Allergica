@testable import Allergica
import Testing

struct DutchPortugueseTests {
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

    @Test func findsTheAllergenInDutchAndPortuguese() throws {
        let cases: [(String, [String])] = [
            ("gluten", ["tarwebloem", "roggemeel", "gerstemout", "haver 10%", "farinha de trigo", "centeio", "cevada"]),
            ("crustaceans", ["garnalen", "kreeft", "krab", "camarão", "lagosta", "caranguejo"]),
            ("eggs", ["eieren", "eigeel", "volle eipoeder", "ovo", "gema de ovo", "ovos"]),
            ("fish", ["zalm", "haring", "ansjovis", "vis", "salmão", "atum", "sardinha", "bacalhau"]),
            ("peanuts", ["pinda's", "aardnoten", "amendoim"]),
            ("soybeans", ["sojalecithine", "sojabonen", "soja", "lecitina de soja"]),
            ("milk", ["magere melkpoeder", "weipoeder", "room", "boter", "kaas", "leite em pó", "manteiga", "queijo"]),
            ("tree_nuts", ["hazelnoten", "walnoten", "amandelen", "cashewnoten", "avelãs", "nozes", "amêndoas"]),
            ("celery", ["selderij", "knolselderij", "aipo"]),
            ("mustard", ["mosterd", "mostarda"]),
            ("sesame", ["sesamzaad", "sesamolie", "sésamo", "gergelim"]),
            ("sulphites", ["sulfieten", "zwaveldioxide", "e220", "dióxido de enxofre"]),
            ("lupin", ["lupine", "tremoço"]),
            ("molluscs", ["mosselen", "oesters", "inktvis", "mexilhão", "ostras", "lulas"]),
            ("apple", ["appelsap", "appelmoes", "maçã", "sumo de maçã"]),
            ("tomato", ["tomatenpuree", "kerstomaten", "tomate", "polpa de tomate"]),
            ("onion", ["ui", "uien", "uienpoeder", "cebola"]),
            ("garlic", ["knoflook", "alho"]),
            ("potato", ["aardappelen", "aardappelzetmeel", "batata", "fécula de batata"]),
            ("carrot", ["wortel", "winterpeen", "cenoura"]),
            ("corn", ["maïs", "maismeel", "milho", "farinha de milho"]),
            ("rice", ["rijstmeel", "rijst", "arroz"]),
            ("sunflower_seeds", ["zonnebloempitten", "sementes de girassol"]),
            ("beef", ["rundvlees", "kalfsvlees", "carne de vaca", "vitela"]),
            ("pork", ["varkensvlees", "spek", "ham", "carne de porco", "presunto", "toucinho"]),
            ("chicken", ["kip", "kipfilet", "frango"]),
            ("honey", ["honing", "mel"]),
            ("yeast", ["gist", "gistextract", "levedura"]),
            ("cocoa", ["cacaomassa", "cacaoboter", "cacau", "manteiga de cacau"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try mentions(key, text), "\(key): \(text)")
            }
        }
    }

    @Test func similarDutchAndPortugueseWordsDoNotMatch() throws {
        let cases: [(String, [String])] = [
            ("apple", ["sinaasappel", "appelsien", "ananas"]),
            ("tomato", ["Peru"]),
            ("citrus", ["citroenzuur", "ácido cítrico"]),
            (
                "milk",
                [
                    "kokosmelk",
                    "melkzuur",
                    "cacaoboter",
                    "leite de coco",
                    "manteiga de cacau",
                    "ácido láctico",
                    "weiße Schokolade"
                ]
            ),
            ("molluscs", ["leche en polvo", "choco crispies"]),
            ("beef", ["leche de vaca"]),
            ("gluten", ["moût de raisin"]),
            ("potato", ["zoete aardappel", "batata doce"]),
            ("garlic", ["alho-porro"]),
            ("chestnut", ["castanha de caju"]),
            ("chicken", ["kippenei", "ovos de galinha"]),
            ("beans", ["koffiebonen", "feijão-de-soja"]),
            ("tree_nuts", ["nootmuskaat", "noz-moscada"]),
            ("honey", ["melaço", "meloen"]),
            ("onion", ["bui", "ruim"]),
            ("eggs", ["geit", "eigenschap"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try !mentions(key, text), "\(key): \(text)")
            }
        }
    }

    @Test func glutenFreeAndBuckwheatClaimsAreNoMentionOfGluten() throws {
        for text in ["glutenvrij", "zonder gluten", "vrij van gluten", "sem gluten", "livre de gluten"] {
            #expect(try !mentions("gluten", text), "\(text)")
        }
        for text in ["boekweitmeel", "trigo sarraceno"] {
            #expect(try !mentions("gluten.wheat", text), "\(text)")
            #expect(try mentions("buckwheat", text), "\(text)")
        }
    }

    // MARK: - Statements

    @Test func traceStatementsAreRecognizedInDutchAndPortuguese() {
        let statements = [
            "Kan sporen van melk bevatten.",
            "Kan melk bevatten.",
            "Bevat mogelijk sporen van melk.",
            "Pode conter vestígios de leite.",
            "Pode conter leite.",
            "Produzido num estabelecimento que utiliza leite."
        ]
        for statement in statements {
            let text = IngredientTerms.split("Suiker. " + statement + " Zout.")
            #expect(text.ingredients.contains("suiker"), "\(statement)")
            #expect(text.ingredients.contains("zout"), "\(statement)")
            #expect(text.traces.contains("melk") || text.traces.contains("leite"), "\(statement)")
            #expect(!text.ingredients.contains("melk") && !text.ingredients.contains("leite"), "\(statement)")
        }
    }

    @Test func aWordThatMerelyEndsInKanDoesNotStartAStatement() {
        let text = IngredientTerms.split("Balkan melk, suiker.")
        #expect(text.ingredients.contains("melk"))
        #expect(text.traces.isEmpty)
    }

    @Test func aDeniedAllergenInATraceStatementIsNoMention() {
        let texts = [
            "Water, suiker. Kan sporen van soja bevatten, maar geen melk.",
            "Água, açúcar. Pode conter vestígios de soja, mas sem leite."
        ]
        for text in texts {
            #expect(checker.evaluate(product(text), selectedKeys: ["milk"]).status == .ok, "\(text)")
            #expect(checker.evaluate(product(text), selectedKeys: ["soybeans"]).status == .uncertain, "\(text)")
        }
    }

    // MARK: - Rating

    @Test func aDutchOrPortugueseTextIsRatedLikeAReadableOne() {
        let dutch = "Water, suiker, tarwebloem, palmolie, zout, emulgator (sojalecithine), natuurlijk aroma"
        #expect(checker.evaluate(product(dutch), selectedKeys: ["gluten"]).status == .notOK)
        #expect(checker.evaluate(product(dutch), selectedKeys: ["milk"]).status == .ok)
        let portuguese = "Água, açúcar, farinha de trigo, óleo de palma, sal, emulsionante (lecitina de soja), aroma natural"
        #expect(checker.evaluate(product(portuguese), selectedKeys: ["soybeans"]).status == .notOK)
        #expect(checker.evaluate(product(portuguese), selectedKeys: ["milk"]).status == .ok)
    }
}
