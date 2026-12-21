@testable import Allergica
import SwiftUI
import Testing

struct IngredientTextRecognizerTests {
    @Test func rejoinsWordsSplitByAHyphenAtTheLineEnd() {
        #expect(IngredientTextRecognizer.normalize(lines: ["Zucker, Hasel-", "nüsse, Soja-", "lecithin"])
            == "Zucker, Haselnüsse, Sojalecithin")
    }

    @Test func joinsOtherLinesWithASpace() {
        #expect(IngredientTextRecognizer.normalize(lines: ["Zutaten: Zucker,", "Milchpulver, Salz"])
            == "Zutaten: Zucker, Milchpulver, Salz")
        #expect(IngredientTextRecognizer.normalize(lines: ["Zucker-", "Sirup"]) == "Zucker- Sirup")
    }

    @Test func skipsEmptyLines() {
        #expect(IngredientTextRecognizer.normalize(lines: ["", "  ", "Salz"]) == "Salz")
        #expect(IngredientTextRecognizer.normalize(lines: []).isEmpty)
    }

    @MainActor
    @Test func readsPrintedText() async throws {
        let label = Text(verbatim: "Ingredients: sugar, skimmed milk powder, hazelnuts")
            .font(.system(size: 28))
            .foregroundStyle(.black)
            .padding(24)
            .frame(width: 800, alignment: .leading)
            .background(.white)
        let renderer = ImageRenderer(content: label)
        renderer.scale = 2
        let image = try #require(renderer.uiImage)

        let text = try await IngredientTextRecognizer.recognizeText(in: image)

        #expect(text.localizedCaseInsensitiveContains("milk powder"))
        #expect(text.localizedCaseInsensitiveContains("hazelnuts"))
    }
}
