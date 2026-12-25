@testable import Allergica
import Testing

struct MoreAllergensTests {
    private let checker = CompatibilityChecker()

    private func allergen(_ key: String) throws -> Allergen {
        try #require(AllergenCatalog.allergen(forKey: key), "Missing allergen \(key)")
    }

    private func mentions(_ key: String, _ text: String) throws -> Bool {
        try IngredientTerms.text(text, mentions: allergen(key))
    }

    private func product(
        ingredients: String? = "water, sugar",
        allergens: [String]? = [],
        traces: [String] = [],
        isComplete: Bool = true
    ) -> Product {
        Product(
            barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: ingredients,
            allergenTags: allergens, traceTags: traces, isIngredientsListComplete: isComplete
        )
    }

    // MARK: - Catalog

    @Test func catalogKeysAreUniqueAndEveryNewAllergenHasKeywords() {
        let keys = AllergenCatalog.all.flatMap { [$0.key] + $0.children.map(\.key) }
        #expect(Set(keys).count == keys.count)
        for allergen in AllergenCatalog.more {
            #expect(!allergen.keywords.isEmpty, "\(allergen.key)")
            #expect(allergen.offTag?.hasPrefix("en:") ?? true, "\(allergen.key)")
        }
        #expect(AllergenCatalog.main.count == 14)
        #expect(AllergenCatalog.groups.first?.allergens == AllergenCatalog.main)
        #expect(AllergenCatalog.groups.flatMap(\.allergens) == AllergenCatalog.all)
    }

    @Test func searchFindsTheNewAllergensInEveryLanguage() throws {
        let carrot = try allergen("carrot")
        for query in ["carrot", "Karotte", "Rüebli", "carotte", "carota"] {
            #expect(carrot.matches(query), "\(query)")
        }
        #expect(try allergen("potato").matches("Härdöpfel"))
    }

    @Test func searchForAGroupNameFindsTheGroupInEveryLanguage() throws {
        let fruit = try #require(AllergenCatalog.groups.first { $0.id == "fruit" })
        for query in ["Obst", "obs", "fruit", "Früchte", "frutta", "Fruits"] {
            #expect(fruit.matches(query), "\(query)")
        }
        let meat = try #require(AllergenCatalog.groups.first { $0.id == "meat" })
        for query in ["Fleisch", "meat", "viande", "carne"] {
            #expect(meat.matches(query), "\(query)")
        }
        let main = try #require(AllergenCatalog.groups.first { $0.id == "main" })
        #expect(main.matches("Kennzeichnung"))
    }

    @Test func groupSearchOnlyMatchesTheStartOfAWord() throws {
        let fruit = try #require(AllergenCatalog.groups.first { $0.id == "fruit" })
        #expect(!fruit.matches("ch"))
        #expect(!fruit.matches("o"))
        #expect(!fruit.matches(""))
        #expect(!fruit.matches("=obst"))
        #expect(!fruit.matches("apfel"))
    }

    // MARK: - Rating

    @Test func tagOfAFurtherAllergenIsConfirmed() {
        let result = checker.evaluate(product(allergens: ["en:kiwi"]), selectedKeys: ["kiwi"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "kiwi")])
    }

    @Test func ingredientTextConfirmsAFurtherAllergen() {
        let result = checker.evaluate(product(ingredients: "sugar, apple juice"), selectedKeys: ["apple"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "apple")])
    }

    @Test func furtherAllergenNotMentionedIsOKWithCompleteData() {
        let result = checker.evaluate(product(ingredients: "water, sugar"), selectedKeys: ["apple", "pork"])
        #expect(result.status == .ok)
    }

    @Test func furtherAllergenIsUncertainWithoutACompleteIngredientList() {
        let incomplete = checker.evaluate(product(isComplete: false), selectedKeys: ["apple"])
        let missing = checker.evaluate(product(ingredients: nil), selectedKeys: ["apple"])
        #expect(incomplete.status == .uncertain)
        #expect(missing.status == .uncertain)
    }

    @Test func traceTagOfAFurtherAllergenIsUncertain() {
        let result = checker.evaluate(product(traces: ["en:kiwi"]), selectedKeys: ["kiwi"])
        #expect(result.status == .uncertain)
        #expect(result.reasons == [.mayContain(allergenKey: "kiwi")])
    }

    @Test func notSelectedFurtherAllergensAreIgnored() {
        let result = checker.evaluate(product(ingredients: "apple, pork"), selectedKeys: ["milk"])
        #expect(result.status == .ok)
    }

    // MARK: - Ingredient text as a second source for the main allergens

    @Test func mainAllergenNamedInTheIngredientsButMissingInTheTagsIsNotOK() {
        let result = checker.evaluate(product(ingredients: "sugar, skimmed milk powder"), selectedKeys: ["milk"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "milk")])
    }

    @Test func excludedPhrasesDoNotCountForMainAllergens() {
        let text = "sugar, cocoa butter, coconut milk, peanut butter"
        let result = checker.evaluate(product(ingredients: text), selectedKeys: ["milk"])
        #expect(result.status == .ok)
    }

    @Test func subTypeNamedInTheIngredientsButMissingInTheTagsIsNotOK() {
        let result = checker.evaluate(product(ingredients: "sugar, almonds"), selectedKeys: ["tree_nuts.almonds"])
        #expect(result.status == .notOK)
        #expect(result.reasons == [.contains(allergenKey: "tree_nuts.almonds")])
    }

    @Test func tagStillWinsWhenTheIngredientsDoNotNameTheAllergen() {
        let result = checker.evaluate(product(ingredients: "sugar", allergens: ["en:milk"]), selectedKeys: ["milk"])
        #expect(result.reasons == [.contains(allergenKey: "milk")])
    }

    @Test func ingredientPhotoFindsAFurtherAllergen() {
        let result = IngredientTextChecker().evaluate(text: "Zutaten: Zucker, Rindfleisch", selectedKeys: ["beef"])
        #expect(result.status == .notOK)
        #expect(result.reasons.contains(.contains(allergenKey: "beef")))
    }

    @Test func aGlutenFreeClaimIsNoMentionOfGluten() {
        #expect(checker.evaluate(product(ingredients: "Rice flour, sugar. Gluten-free."), selectedKeys: ["gluten"])
            .status == .ok)
        #expect(checker.evaluate(product(ingredients: "Farine de riz. Sans gluten ajouté."), selectedKeys: ["gluten"])
            .status == .ok)
        #expect(checker.evaluate(product(ingredients: "Wheat flour, sugar"), selectedKeys: ["gluten"]).status == .notOK)
        #expect(checker.evaluate(product(ingredients: "Farine de blé. Sans gluten ajouté."), selectedKeys: ["gluten"])
            .status == .notOK)
    }

    // MARK: - Keywords

    @Test func findsTheAllergenInEveryLanguage() throws {
        let cases: [(String, [String])] = [
            ("apple", ["apple juice", "Apfelsaft", "jus de pomme", "succo di mela", "zumo de manzana", "pommes"]),
            ("pear", ["pear puree", "Birnensaft", "poire", "purea di pera"]),
            ("peach", ["peach", "Pfirsich", "pêche", "pesca", "nectarine"]),
            ("cherry", ["cherry", "Kirschen", "cerise", "ciliegie"]),
            ("strawberry", ["strawberries", "Erdbeeren", "fraises", "fragole"]),
            ("banana", ["banana", "Banane", "plátano"]),
            ("citrus", ["orange juice", "Zitronensaft", "citron", "limone", "naranja", "Apfelsine"]),
            ("melon", ["melon", "Wassermelone", "pastèque", "anguria"]),
            ("tomato", ["tomato paste", "Tomatenmark", "sauce tomate", "passata di pomodoro", "ketchup"]),
            ("carrot", ["carrots", "Karotten", "Rüebli", "carottes", "carote", "zanahoria"]),
            ("potato", ["potato starch", "Kartoffelstärke", "Härdöpfel", "pommes de terre", "patate"]),
            ("garlic", ["garlic powder", "Knoblauch", "ail", "aglio", "ajo"]),
            ("onion", ["onion", "Zwiebel", "oignons", "cipolla", "cebolla"]),
            ("bell_pepper", ["paprika", "Peperoni", "poivron", "peperoni"]),
            ("peas", ["pea protein", "Erbsen", "petits pois", "piselli"]),
            ("chickpeas", ["chickpeas", "Kichererbsen", "pois chiches", "ceci", "hummus"]),
            ("lentils", ["lentils", "Linsen", "lentilles", "lenticchie"]),
            ("beans", ["kidney beans", "Bohnen", "haricots verts", "fagioli", "habas"]),
            ("buckwheat", ["buckwheat flour", "Buchweizenmehl", "sarrasin", "grano saraceno"]),
            ("corn", ["corn syrup", "Maisstärke", "maïs", "mais", "polenta"]),
            ("rice", ["rice flour", "Reismehl", "riz", "riso", "arroz"]),
            ("sunflower_seeds", ["sunflower oil", "Sonnenblumenöl", "huile de tournesol", "olio di girasole"]),
            ("poppy_seeds", ["poppy seeds", "Mohn", "pavot", "semi di papavero"]),
            ("flaxseed", ["flaxseed", "Leinsamen", "graines de lin", "semi di lino"]),
            ("coconut", ["coconut milk", "Kokosöl", "noix de coco", "cocco"]),
            ("pine_nuts", ["pine nuts", "Pinienkerne", "pignons", "pinoli"]),
            ("chestnut", ["chestnut", "Kastanien", "châtaigne", "castagne"]),
            ("beef", ["beef", "Rinderbrühe", "Rindfleisch", "bœuf", "manzo", "Kalbfleisch"]),
            ("pork", ["pork", "Schweinefett", "Schinken", "jambon", "prosciutto", "bacon"]),
            ("chicken", ["chicken", "Hühnerbrühe", "Hähnchen", "poulet", "pollo", "Geflügel"]),
            ("turkey", ["turkey", "Putenbrust", "dinde", "tacchino"]),
            ("lamb", ["lamb", "Lammfleisch", "agneau", "agnello"]),
            ("gelatin", ["gelatin", "Gelatine", "gélatine", "gelatina"]),
            ("honey", ["honey", "Honig", "miel", "miele"]),
            ("yeast", ["yeast", "Hefe", "levure", "lievito"]),
            ("cocoa", ["cocoa butter", "Kakaopulver", "chocolat", "cioccolato", "Schokolade"]),
            ("mushrooms", ["mushrooms", "Pilze", "champignons", "funghi"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try mentions(key, text), "\(key): \(text)")
            }
        }
    }

    @Test func doesNotMistakeSimilarWords() throws {
        let cases: [(String, [String])] = [
            ("apple", ["pineapple juice", "pommes frites", "pommes de terre", "melanzane"]),
            ("pear", ["pearl barley", "peanuts", "peach"]),
            ("peach", ["pêche durable", "pesca sostenibile"]),
            ("cherry", ["cherry tomatoes", "tomates cerises"]),
            ("citrus", ["citric acid", "Zitronensäure", "acide citrique", "ácido cítrico", "lemonade", "Limonade"]),
            ("peas", ["peanuts", "pear", "chickpeas", "pois chiches"]),
            ("carrot", ["beta-carotene", "carotène", "carotenoids"]),
            ("beans", ["coffee beans", "cocoa beans", "fèves de cacao", "Bohnenkraut", "soya bean"]),
            ("corn", ["cornichons", "corned beef", "maison"]),
            ("mango", ["Mangold"]),
            ("chicken", ["chickpeas", "Hühnerei", "œufs de poule", "pollock", "uova di gallina"]),
            ("pork", ["porcini"]),
            ("lamb", ["lambrusco", "Lambertsnuss"]),
            ("gelatin", ["gelatinized starch", "gelato"]),
            ("honey", ["honeydew melon", "Honigmelone"]),
            ("rice", ["Reise", "price"]),
            ("yeast", ["levure chimique"]),
            ("turkey", ["Product of Turkey"]),
            ("beans", ["Jelly beans"]),
            ("citrus", ["slaked lime", "treated with lime", "limestone", "Sublime", "Limburger"]),
            ("flaxseed", ["linguine", "Linzer Torte", "lingot"]),
            ("sulphites", ["E 150d", "Type 220", "Tel 220 456"]),
            ("mushrooms", ["bolero", "Bolognese"]),
            ("cherry", ["amaretto", "amaranth"]),
            ("corn", ["sweet potato"])
        ]
        for (key, texts) in cases {
            for text in texts {
                #expect(try !mentions(key, text), "\(key): \(text)")
            }
        }
    }

    // MARK: - Words inside German compounds and other languages

    @Test func ingredientWordsInCompoundsAndOtherLanguagesAreFound() throws {
        let words: [String: [String]] = [
            "onion": ["Röstzwiebeln", "Frühlingszwiebeln", "Wild Pepper, Scallion, Black Pepper"],
            "cherry": ["Sauerkirschen", "griottes", "purea di amarene"],
            "celery": ["Knollensellerie", "Staudensellerie"],
            "beans": ["Kidneybohnen", "Ackerbohnen"],
            "honey": ["Akazienhonig"],
            "melon": ["Honigmelone"],
            "molluscs": ["Miesmuscheln", "seiches"],
            "pork": ["Bauchspeck"],
            "gelatin": ["Speisegelatine"],
            "corn": ["Zuckermais", "Vollkornmais", "wheat flour, sweetcorn"],
            "rice": ["Vollkornreis", "Basmatireis"],
            "sulphites": ["Kaliummetabisulfit", "antioxydant (E 224)", "conservateur E 220"],
            "eggs": ["œuf", "Hühnereiweiß"],
            "fish": ["atún", "Sardellen"],
            "crustaceans": ["gambas", "langoustines"],
            "lupin": ["altramuces"],
            "gluten": ["Hartweizengrieß", "Vollkornweizenmehl", "farine de blé"],
            "gluten.wheat": ["farine de blé", "Hartweizen", "froment"],
            "citrus": ["Organic Lime Juice", "limes", "jus de citron"],
            "flaxseed": ["lin brun, lin jaune", "lino dorado"],
            "mushrooms": ["huile, bolet, curcuma", "lion's mane extract", "lion’s mane extract"]
        ]
        for (key, list) in words {
            for word in list {
                #expect(try mentions(key, word), "\(key): \(word)")
            }
        }
    }

    @Test func wordsInsideOtherWordsDoNotMatch() throws {
        #expect(try !mentions("gluten", "Buchweizenmehl, farine de blé noir"))
        #expect(try !mentions("gluten.wheat", "Buchweizen"))
        #expect(try !mentions("rice", "Preiselbeeren"))
        #expect(try !mentions("eggs", "Milcheiweiss, Sojaeiweiss, Erbseneiweiss"))
        #expect(try !mentions("beans", "Kakaobohnen, Kaffeebohnen, Vanillebohnen"))
        #expect(try !mentions("honey", "Honigmelone"))
        #expect(try !mentions("bell_pepper", "Peperoncino"))
    }

    // MARK: - Words that only look like an allergen

    @Test func falseFriendsFoundInProductDataDoNotMatch() throws {
        #expect(try !mentions("lentils", "linseed, sugar"))
        #expect(try !mentions("pear", "poireau, carotte"))
        #expect(try !mentions("turkey", "graines de pavot bleu"))
        #expect(try !mentions("apple", "Säuerungsmittel: Äpfelsäure"))
        #expect(try !mentions("citrus", "Säuerungsmittel: Citronensäure"))
        #expect(try !mentions("chestnut", "semillas de lino marrón"))
        #expect(try !mentions("beans", "stabilizers: locust bean gum"))
        #expect(try !mentions("gluten", "Maltodextrin, Süssungsmittel: Maltit, Maltosesirup, maltodestrina"))
        #expect(try !mentions("milk", "Säuerungsmittel: Milchsäure, Milchsäurekulturen, crème de tartre"))
    }

    @Test func theRealIngredientsStillMatch() throws {
        #expect(try mentions("lentils", "Linsenmehl, Salz"))
        #expect(try mentions("pear", "poires, sucre"))
        #expect(try mentions("turkey", "pavo, sal"))
        #expect(try mentions("apple", "Apfelsaft, Zucker"))
        #expect(try mentions("citrus", "Zitronensaft, Zucker"))
        #expect(try mentions("chestnut", "crème de marrons"))
        #expect(try mentions("beans", "green beans, salt"))
        #expect(try mentions("gluten", "Gerstenmalzextrakt, Maltodextrin"))
        #expect(try mentions("gluten", "malt extract"))
        #expect(try mentions("gluten", "malto d'orzo"))
        #expect(try mentions("milk", "Vollmilchpulver, Milchsäurekulturen"))
    }
}
