import SwiftUI

/// Opens the share sheet with the branded image card of a rated product and a text summary.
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
            preview: SharePreview(title, icon: Image(.logo))
        ) {
            label
        }
    }
}
