@testable import Allergica
import Foundation
import Testing

struct ProductLinkTests {
    private let barcode = "3017620422003"

    @Test func editLinkOpensTheFormOfTheBarcode() {
        let url = Product.openFoodFactsEditURL(forBarcode: barcode)?.absoluteString
        #expect(url == "https://world.openfoodfacts.org/cgi/product.pl?type=edit&code=3017620422003")
    }

    @Test func addLinkOpensTheFormForANewProductWithTheBarcode() {
        let url = Product.openFoodFactsAddURL(forBarcode: barcode)?.absoluteString
        #expect(url ==
            "https://world.openfoodfacts.org/cgi/product.pl?type=search_or_add&action=process&code=3017620422003")
    }
}
