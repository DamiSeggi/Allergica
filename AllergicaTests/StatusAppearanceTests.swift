@testable import Allergica
import Testing

struct StatusAppearanceTests {
    private let product = Product(
        barcode: "3017620422003", name: "Test", brand: nil, imageURL: nil, ingredientsText: nil,
        allergenTags: [], traceTags: [], isIngredientsListComplete: true
    )

    @Test func aBarcodeThatIsNotFoundHasItsOwnLook() {
        let appearance = ScanOutcome.notFound(barcode: "123").appearance
        #expect(appearance.symbol == "magnifyingglass.circle.fill")
        #expect(appearance.symbol != CompatibilityStatus.uncertain.symbol)
    }

    @Test func otherOutcomesKeepTheLookOfTheirStatus() {
        let notOK = CompatibilityResult(status: .notOK, reasons: [.contains(allergenKey: "milk")])
        #expect(ScanOutcome.found(product, notOK).appearance.symbol == CompatibilityStatus.notOK.symbol)
        #expect(ScanOutcome.lookupFailed(barcode: "123", error: .offline).appearance.symbol
            == CompatibilityStatus.uncertain.symbol)
        #expect(ScanOutcome.ingredientsPhoto(text: "milk", result: notOK).appearance.symbol
            == CompatibilityStatus.notOK.symbol)
    }

    @Test func aBarcodeThatIsNotFoundIsStillRatedUncertain() {
        #expect(ScanOutcome.notFound(barcode: "123").status == .uncertain)
    }
}
