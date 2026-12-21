import Foundation

/// Result of scanning a barcode and checking it against the user's allergies.
nonisolated enum ScanOutcome: Equatable, Identifiable, Sendable {
    case found(Product, CompatibilityResult)
    case notFound(barcode: String)
    case lookupFailed(barcode: String, error: ProductLookupError)
    /// Ingredients read from a photo of the packaging, which has no barcode and no product data.
    case ingredientsPhoto(text: String, result: CompatibilityResult)

    var id: String {
        switch self {
        case let .found(product, _): "found-\(product.barcode)"
        case let .notFound(barcode): "not-found-\(barcode)"
        case let .lookupFailed(barcode, _): "failed-\(barcode)"
        case let .ingredientsPhoto(text, _): "photo-\(text.hashValue)"
        }
    }

    /// The scanned or typed barcode; `nil` for results that were not looked up by barcode.
    var barcode: String? {
        switch self {
        case let .found(product, _): product.barcode
        case let .notFound(barcode), let .lookupFailed(barcode, _): barcode
        case .ingredientsPhoto: nil
        }
    }

    /// Anything other than a complete, successful check is rated as uncertain.
    var status: CompatibilityStatus {
        switch self {
        case let .found(_, result), let .ingredientsPhoto(_, result): result.status
        case .notFound, .lookupFailed: .uncertain
        }
    }
}
