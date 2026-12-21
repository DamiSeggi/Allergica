import SwiftUI
import UniformTypeIdentifiers

/// A rated product that is shared as a branded image. The image is created when the share target asks for it.
nonisolated struct ProductShareImage: Transferable {
    private static let imageTimeout: TimeInterval = 5
    static let renderScale: CGFloat = 3

    struct RenderError: Error {}

    let product: Product
    let result: CompatibilityResult

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            try await item.pngData()
        }
        .suggestedFileName("Allergica.png")
    }

    /// Renders the card as PNG. A product image that cannot be loaded in time is replaced by the placeholder.
    func pngData() async throws -> Data {
        let imageData = await Self.loadImageData(from: product.imageURL)
        guard let data = await render(imageData: imageData) else { throw RenderError() }
        return data
    }

    @MainActor
    private func render(imageData: Data?) -> Data? {
        let card = ShareCard(
            product: product,
            result: result,
            productImage: imageData.flatMap { UIImage(data: $0) },
            date: Date()
        )
        let renderer = ImageRenderer(content: card)
        renderer.scale = Self.renderScale
        return renderer.uiImage?.pngData()
    }

    private static func loadImageData(from url: URL?) async -> Data? {
        guard let url else { return nil }
        let request = URLRequest(url: url, timeoutInterval: imageTimeout)
        return try? await URLSession.shared.data(for: request).0
    }
}
