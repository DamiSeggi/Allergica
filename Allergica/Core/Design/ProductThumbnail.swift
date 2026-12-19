import SwiftUI

/// Square product image with a placeholder, used in lists and on the result screen.
struct ProductThumbnail: View {
    let url: URL?
    let size: CGFloat
    var cornerRadius: CGFloat = Theme.Radius.small

    var body: some View {
        AsyncImage(url: url) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Image(systemName: "photo")
                .foregroundStyle(Theme.Palette.secondaryText)
        }
        .frame(width: size, height: size)
        .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: cornerRadius))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityHidden(true)
    }
}

#Preview {
    ProductThumbnail(url: nil, size: Theme.Size.thumbnailLarge)
}
