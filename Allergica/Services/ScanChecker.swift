import Foundation

/// Looks up a barcode and rates the product against the user's allergies.
struct ScanChecker {
    private let lookup: any ProductLookup
    private let checker = CompatibilityChecker()

    init(lookup: any ProductLookup = OpenFoodFactsService(userAgent: AppConfig.userAgent)) {
        self.lookup = lookup
    }

    func check(barcode: String, selectedKeys: Set<String>) async -> ScanOutcome {
        do {
            guard let product = try await lookup.product(forBarcode: barcode) else {
                return .notFound(barcode: barcode)
            }
            return .found(product, checker.evaluate(product, selectedKeys: selectedKeys))
        } catch let error as ProductLookupError {
            return .lookupFailed(barcode: barcode, error: error)
        } catch {
            return .lookupFailed(barcode: barcode, error: .invalidResponse)
        }
    }
}
