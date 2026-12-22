@testable import Allergica
import Foundation
import Testing
import UIKit

struct ShareTextTests {
    private let product = Product(
        barcode: "3017620422003", name: "Nutella", brand: "Ferrero", imageURL: nil,
        ingredientsText: "sugar, skimmed milk powder", allergenTags: ["en:milk"], traceTags: [],
        isIngredientsListComplete: true
    )

    @Test func separatesProductRatingReasonsLinkAndReminderByBlankLines() {
        let result = CompatibilityResult(status: .notOK, reasons: [
            .contains(allergenKey: "milk"), .mayContain(allergenKey: "peanuts")
        ])
        let sections = ShareText.make(for: product, result: result).components(separatedBy: "\n\n")

        #expect(sections.count == 5)
        #expect(sections[0] == "Nutella · Ferrero")
        #expect(sections[1].contains(String(localized: result.status.title)))
        #expect(sections[1].hasSuffix(String(localized: Disclaimer.senderOnlyNotice)))
        #expect(sections[2].components(separatedBy: "\n").count == 2)
        #expect(sections[2].hasPrefix("• " + CompatibilityResult.Reason.contains(allergenKey: "milk").text))
        #expect(sections[3] == "https://world.openfoodfacts.org/product/3017620422003")
    }

    @Test func omitsMissingNameAndBrandAndEmptyReasons() {
        let unnamed = Product(
            barcode: "12345670", name: nil, brand: nil, imageURL: nil, ingredientsText: nil,
            allergenTags: nil, traceTags: [], isIngredientsListComplete: false
        )
        let text = ShareText.make(for: unnamed, result: CompatibilityResult(status: .ok, reasons: []))
        let sections = text.components(separatedBy: "\n\n")

        #expect(sections.count == 4)
        #expect(sections[0] == String(localized: "Unknown product"))
        #expect(sections[1].contains(String(localized: CompatibilityStatus.ok.title)))
        #expect(!text.contains("•"))
    }

    @Test func rendersBrandedCardAsPNG() async throws {
        let result = CompatibilityResult(status: .notOK, reasons: [.contains(allergenKey: "milk")])
        let data = try await ProductShareImage(product: product, result: result).pngData()

        #expect(data.prefix(4) == Data([0x89, 0x50, 0x4E, 0x47]))
        let image = try #require(UIImage(data: data))
        #expect(image.size.width == ShareCard.width * ProductShareImage.renderScale)
    }
}
