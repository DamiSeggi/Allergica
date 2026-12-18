import Foundation

/// Failure modes of a product lookup. None of them may be interpreted as "safe".
nonisolated enum ProductLookupError: Error, Equatable, Sendable {
    case invalidBarcode
    case offline
    case timedOut
    case rateLimited
    case serverError(statusCode: Int)
    case invalidResponse
}

/// Source of product data. `nil` means the barcode is unknown to the source.
nonisolated protocol ProductLookup: Sendable {
    func product(forBarcode barcode: String) async throws -> Product?
}
