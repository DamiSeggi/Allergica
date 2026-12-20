@testable import Allergica
import Foundation
import Testing

struct LocalizationTests {
    private static let languages = ["en", "de", "fr", "it"]

    /// Finds `Allergica/<name>` by walking up from this file.
    private func catalogEntries(named name: String) throws -> [String: [String: Any]] {
        var directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while directory.path != "/" {
            let candidate = directory.appendingPathComponent("Allergica/\(name)")
            if let data = try? Data(contentsOf: candidate) {
                let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
                return try #require(root["strings"] as? [String: [String: Any]])
            }
            directory.deleteLastPathComponent()
        }
        throw CocoaError(.fileNoSuchFile)
    }

    private func value(of entry: [String: Any], language: String) -> String? {
        let localizations = entry["localizations"] as? [String: [String: Any]]
        let unit = localizations?[language]?["stringUnit"] as? [String: Any]
        return unit?["value"] as? String
    }

    @Test(arguments: ["Localizable.xcstrings", "InfoPlist.xcstrings"])
    func everyKeyIsTranslatedIntoAllLanguages(catalog: String) throws {
        let entries = try catalogEntries(named: catalog)
        #expect(!entries.isEmpty)
        for (key, entry) in entries {
            for language in Self.languages {
                let translation = value(of: entry, language: language)
                #expect(translation?.isEmpty == false, "\(key) is missing \(language)")
            }
        }
    }

    @Test func placeholdersMatchTheSourceTextInEveryLanguage() throws {
        let entries = try catalogEntries(named: "Localizable.xcstrings")
        for (key, entry) in entries {
            let expected = key.components(separatedBy: "%@").count
            for language in Self.languages {
                let translation = value(of: entry, language: language) ?? ""
                #expect(translation.components(separatedBy: "%@").count == expected, "\(key) (\(language))")
            }
        }
    }

    @Test func everyAllergenNameAndDetailHasATranslation() throws {
        let entries = try catalogEntries(named: "Localizable.xcstrings")
        // Names arrive in the language of the test run, so both keys and translations count.
        let translations = entries.values.flatMap { entry in
            Self.languages.compactMap { value(of: entry, language: $0) }
        }
        let known = Set(entries.keys).union(translations)
        let allergens = AllergenCatalog.all + AllergenCatalog.all.flatMap(\.children)
        for allergen in allergens {
            #expect(known.contains(allergen.name), "\(allergen.name)")
            if let detail = allergen.detail {
                #expect(known.contains(detail), "\(detail)")
            }
        }
    }

    @Test func legalDocumentsHaveTheSameStructureInEveryLanguage() {
        let all = [LegalContent.english, LegalContent.german, LegalContent.french, LegalContent.italian]
        func structure(_ texts: LegalContent.Texts) -> [Int] {
            [texts.dataSources, texts.disclaimer, texts.privacy, texts.imprint].map(\.sections.count)
        }
        let reference = structure(all[0])
        for texts in all {
            #expect(structure(texts) == reference)
            for document in [texts.dataSources, texts.disclaimer, texts.privacy, texts.imprint] {
                #expect(!document.title.isEmpty)
                #expect(document.sections.allSatisfy { !$0.body.isEmpty })
            }
        }
    }

    @Test func imprintIsFilledIn() {
        for texts in [LegalContent.english, LegalContent.german, LegalContent.french, LegalContent.italian] {
            let body = texts.imprint.sections.first?.body ?? ""
            #expect(body.contains("@"))
            #expect(!body.contains("["))
        }
    }
}
