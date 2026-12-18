import SwiftUI

/// Filled, full-width primary action button.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.Palette.accent, in: RoundedRectangle(cornerRadius: Theme.Radius.button))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Subtle outlined secondary button.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.Palette.accent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.button))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

extension View {
    /// Soft card surface used for grouped content.
    func cardStyle() -> some View {
        padding(Theme.Spacing.md)
            .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        Button("Primary") {}.buttonStyle(PrimaryButtonStyle())
        Button("Secondary") {}.buttonStyle(SecondaryButtonStyle())
        Text("Card").cardStyle()
    }
    .padding()
}
