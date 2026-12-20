@testable import Allergica
import Testing

struct BarcodeTests {
    @Test(arguments: ["12345678", "012345678905", "4006381333931", "04006381333931"])
    func acceptsBarcodesOfEightToFourteenDigits(barcode: String) {
        #expect(Barcode.isValid(barcode))
    }

    @Test(arguments: ["", "1234567", "123456789012345", "4006381 33393", "400638133393a", "١٢٣٤٥٦٧٨"])
    func rejectsOtherInput(barcode: String) {
        #expect(!Barcode.isValid(barcode))
    }

    @Test func keepsOnlyTheDigitsOfTheInput() {
        #expect(Barcode.digits(in: " 4 006381-333931\n") == "4006381333931")
        #expect(Barcode.digits(in: "abc") == "")
    }
}
