import Foundation

/// Result of scanning a barcode and checking it against the user's allergies.
nonisolated enum ScanOutcome: Equatable, Identifiable, Sendable {
    case found(Product, CompatibilityResult)
    case notFound(barcode: String)
    case lookupFailed(barcode: String, error: ProductLookupError)

    var id: String {
        switch self {
        case let .found(product, _): "found-\(product.barcode)"
        case let .notFound(barcode): "not-found-\(barcode)"
        case let .lookupFailed(barcode, _): "failed-\(barcode)"
        }
    }

    /// Anything other than a complete, successful check is rated as uncertain.
    var status: CompatibilityStatus {
        switch self {
        case let .found(_, result): result.status
        case .notFound, .lookupFailed: .uncertain
        }
    }
}
