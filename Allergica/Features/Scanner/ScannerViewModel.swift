import Foundation
import Observation
import UIKit

/// Drives the scan flow: barcode in, product lookup, compatibility rating out.
@Observable
final class ScannerViewModel {
    enum Phase: Equatable {
        case scanning
        case loading(barcode: String)
        case readingPhoto
        case result
    }

    private(set) var phase: Phase = .scanning
    private(set) var outcome: ScanOutcome?
    /// Set when a photo of the ingredients contained no readable text; shown to the user and cleared on dismiss.
    var didFailToReadPhoto = false

    private let scanChecker: ScanChecker
    private let textChecker = IngredientTextChecker()
    private var lookupTask: Task<Void, Never>?

    init(scanChecker: ScanChecker = ScanChecker()) {
        self.scanChecker = scanChecker
    }

    /// Starts a lookup for a scanned or typed barcode. Ignored while another one is in progress or shown.
    func lookUp(_ barcode: String, selectedKeys: Set<String>) {
        guard phase == .scanning else { return }
        start(barcode: barcode, selectedKeys: selectedKeys)
    }

    /// Reads the ingredients from a photo of the packaging and rates the text. Ignored while another check runs.
    func readIngredients(from image: UIImage, selectedKeys: Set<String>) {
        guard phase == .scanning else { return }
        lookupTask?.cancel()
        outcome = nil
        phase = .readingPhoto
        lookupTask = Task {
            let text = try? await IngredientTextRecognizer.recognizeText(in: image)
            guard !Task.isCancelled else { return }
            if let text, !text.isEmpty {
                outcome = .ingredientsPhoto(
                    text: text,
                    result: textChecker.evaluate(text: text, selectedKeys: selectedKeys)
                )
                phase = .result
            } else {
                didFailToReadPhoto = true
                phase = .scanning
            }
        }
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
        if phase != .scanning, phase != .result {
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
