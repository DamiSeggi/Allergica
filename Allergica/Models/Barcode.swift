/// Rules for product barcodes (EAN-8, UPC-A, EAN-13 and GTIN-14).
nonisolated enum Barcode {
    private static let lengths = 8 ... 14

    /// The digits of typed or pasted input, without spaces, dashes or other characters.
    static func digits(in input: String) -> String {
        input.filter(isDigit)
    }

    static func isValid(_ barcode: String) -> Bool {
        lengths.contains(barcode.count) && barcode.allSatisfy(isDigit)
    }

    private static func isDigit(_ character: Character) -> Bool {
        character.isASCII && character.isNumber
    }
}
