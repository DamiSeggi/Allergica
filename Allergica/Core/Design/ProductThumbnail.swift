import SwiftUI
import UIKit

/// Square product image with a placeholder, used in lists and on the result screen.
struct ProductThumbnail: View {
    let url: URL?
    /// Shown instead of loading `url`; an `AsyncImage` cannot be rendered to an image.
    var preloadedImage: UIImage?
    let size: CGFloat
    var cornerRadius: CGFloat = Theme.Radius.small
    /// Behind the image and its placeholder; differs from the default where the thumbnail sits on a surface.
    var backgroundColor: Color = Theme.Palette.surface

    var body: some View {
        image
            .frame(width: size, height: size)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: cornerRadius))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .accessibilityHidden(true)
    }

    @ViewBuilder private var image: some View {
        if let preloadedImage {
            Image(uiImage: preloadedImage).resizable().scaledToFit()
        } else {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Image(systemName: "photo")
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
        }
    }
}

#Preview {
    ProductThumbnail(url: nil, size: Theme.Size.thumbnailLarge)
}
