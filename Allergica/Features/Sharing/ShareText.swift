import Foundation

/// Text summary of a rated product, sent along with the shared image.
/// Sections are separated by a blank line: product, rating with its note, reasons, link and packaging reminder.
enum ShareText {
    static func make(for product: Product, result: CompatibilityResult) -> String {
        var sections = [title(of: product), statusSection(for: result.status)]
        if !result.reasons.isEmpty {
            sections.append(result.reasons.map { "• \($0.text)" }.joined(separator: "\n"))
        }
        if let url = product.openFoodFactsPageURL {
            sections.append(url.absoluteString)
        }
        sections.append(String(localized: Disclaimer.packagingNotice))
        return sections.joined(separator: "\n\n")
    }

    static func title(of product: Product) -> String {
        [product.displayName, product.brand]
            .compactMap(\.self)
            .joined(separator: " · ")
    }

    private static func statusSection(for status: CompatibilityStatus) -> String {
        let symbol = switch status {
        case .ok: "✅"
        case .notOK: "⛔️"
        case .uncertain: "⚠️"
        }
        return "\(symbol) \(String(localized: status.title))\n\(String(localized: Disclaimer.senderOnlyNotice))"
    }
}
