import SwiftUI

/// Share-sheet button styled like the heart button next to it.
struct ShareButton: View {
    let product: Product
    let result: CompatibilityResult

    var body: some View {
        ProductShareLink(product: product, result: result) {
            Image(systemName: "square.and.arrow.up")
                .iconButtonLabel(color: Theme.Palette.secondaryText)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Share")
    }
}
