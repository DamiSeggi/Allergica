import ImageIO
import UIKit
import Vision

/// Reads the text of photographed ingredient lists on the device. The images never leave the phone.
enum IngredientTextRecognizer {
    /// Recognizes the text of the photo and returns it as running text. Empty if nothing was readable.
    static func recognizeText(in image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else { return "" }
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        let observations = try await request.perform(on: cgImage, orientation: orientation)
        return normalize(lines: observations.compactMap { $0.topCandidates(1).first?.string })
    }

    /// Joins the recognized lines into running text: a word split by a hyphen at the end of a line is
    /// put back together, other line breaks become spaces.
    static func normalize(lines: [String]) -> String {
        var text = ""
        for line in lines.map({ $0.trimmingCharacters(in: .whitespaces) }) where !line.isEmpty {
            if text.hasSuffix("-"), line.first?.isLowercase == true {
                text.removeLast()
                text += line
            } else {
                text += text.isEmpty ? line : " " + line
            }
        }
        return text
    }
}

private extension CGImagePropertyOrientation {
    /// The orientation of a camera photo, so the text is read the right way up.
    init(_ orientation: UIImage.Orientation) {
        self = switch orientation {
        case .up: .up
        case .upMirrored: .upMirrored
        case .down: .down
        case .downMirrored: .downMirrored
        case .left: .left
        case .leftMirrored: .leftMirrored
        case .right: .right
        case .rightMirrored: .rightMirrored
        @unknown default: .up
        }
    }
}
