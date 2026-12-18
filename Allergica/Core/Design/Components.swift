import SwiftUI

/// Shared look of the full-width action buttons; dims while pressed or disabled.
private struct ActionButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let fill: Color
    let foreground: Color
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
            .background(fill, in: RoundedRectangle(cornerRadius: Theme.Radius.button))
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.5)
    }
}

/// Filled, full-width primary action button.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ActionButtonBody(configuration: configuration, fill: Theme.Palette.accent, foreground: .white)
    }
}

/// Subtle secondary button.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ActionButtonBody(configuration: configuration, fill: Theme.Palette.surface, foreground: Theme.Palette.accent)
    }
}

/// One-point separator line in the theme's separator color.
struct HairlineDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.Palette.separator)
            .frame(height: 1)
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
