import Foundation
import Observation

/// Drives the scan flow: barcode in, product lookup, compatibility rating out.
@Observable
final class ScannerViewModel {
    enum Phase: Equatable {
        case scanning
        case loading(barcode: String)
        case result
    }

    private(set) var phase: Phase = .scanning
    private(set) var outcome: ScanOutcome?

    private let lookup: any ProductLookup
    private let checker = CompatibilityChecker()
    private var lookupTask: Task<Void, Never>?

    init(lookup: any ProductLookup = OpenFoodFactsService(userAgent: AppConfig.userAgent)) {
        self.lookup = lookup
    }

    /// Starts a lookup for a scanned barcode. Ignored while another scan is in progress.
    func scan(_ barcode: String, selectedKeys: Set<String>) {
        guard phase == .scanning else { return }
        start(barcode: barcode, selectedKeys: selectedKeys)
    }

    /// Repeats the lookup after a failed one.
    func retry(selectedKeys: Set<String>) {
        guard case let .lookupFailed(barcode, _) = outcome else { return }
        start(barcode: barcode, selectedKeys: selectedKeys)
    }

    /// Closes the result and resumes scanning.
    func finishResult() {
        guard phase == .result else { return }
        outcome = nil
        phase = .scanning
    }

    /// Stops a running lookup, e.g. when the scanner tab is left.
    func cancel() {
        lookupTask?.cancel()
        if case .loading = phase {
            phase = .scanning
        }
    }

    private func start(barcode: String, selectedKeys: Set<String>) {
        lookupTask?.cancel()
        outcome = nil
        phase = .loading(barcode: barcode)
        lookupTask = Task {
            let result = await evaluate(barcode: barcode, selectedKeys: selectedKeys)
            guard !Task.isCancelled else { return }
            outcome = result
            phase = .result
        }
    }

    private func evaluate(barcode: String, selectedKeys: Set<String>) async -> ScanOutcome {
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
