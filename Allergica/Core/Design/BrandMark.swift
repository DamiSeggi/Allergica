import SwiftUI

/// The Allergica logo on a rounded tile in the shape of the app icon.
struct BrandMark: View {
    var size: CGFloat = Theme.Size.brandMark

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.2237, style: .continuous)
        Image(.logo)
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .foregroundStyle(Theme.Palette.accent)
            .frame(width: size, height: size)
            .background(Theme.Palette.background, in: shape)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Theme.Palette.separator, lineWidth: Theme.Size.hairline))
            .shadow(color: .black.opacity(0.08), radius: size * 0.08, y: size * 0.03)
            .accessibilityHidden(true)
    }
}

#Preview {
    BrandMark(size: 120)
        .padding()
}
