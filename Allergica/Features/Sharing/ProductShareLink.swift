import SwiftUI

/// Opens the share sheet with the branded image card of a rated product and a text summary.
/// The share sheet header shows `ShareIcon`, a colored copy of the app icon, because the monochrome logo has no
/// colors of its own.
struct ProductShareLink<Label: View>: View {
    let product: Product
    let result: CompatibilityResult
    @ViewBuilder let label: Label

    var body: some View {
        let title = ShareText.title(of: product)
        ShareLink(
            item: ProductShareImage(product: product, result: result),
            subject: Text(title),
            message: Text(ShareText.make(for: product, result: result)),
            preview: SharePreview(title, image: Image(.shareIcon), icon: Image(.shareIcon))
        ) {
            label
        }
    }
}
