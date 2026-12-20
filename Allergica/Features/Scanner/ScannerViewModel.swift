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

    private let scanChecker: ScanChecker
    private var lookupTask: Task<Void, Never>?

    init(scanChecker: ScanChecker = ScanChecker()) {
        self.scanChecker = scanChecker
    }

    /// Starts a lookup for a scanned or typed barcode. Ignored while another one is in progress or shown.
    func lookUp(_ barcode: String, selectedKeys: Set<String>) {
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
            let result = await scanChecker.check(barcode: barcode, selectedKeys: selectedKeys)
            guard !Task.isCancelled else { return }
            outcome = result
            phase = .result
        }
    }
}
