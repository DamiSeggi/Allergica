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
        ActionButtonBody(configuration: configuration, fill: Theme.Palette.actionFill, foreground: .white)
    }
}

/// Button style without a pressed-state highlight, for rows that expand in place.
struct NoHighlightButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

/// Disclosure style for sections that expand in place: trailing chevron, no pressed-state highlight.
struct InlineDisclosureStyle: DisclosureGroupStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(Theme.Motion.resolved(Theme.Motion.disclosure, reduceMotion: reduceMotion)) {
                    configuration.isExpanded.toggle()
                }
            } label: {
                HStack {
                    configuration.label
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.Palette.secondaryText)
                        .rotationEffect(.degrees(configuration.isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(NoHighlightButtonStyle())
            .accessibilityValue(configuration.isExpanded ? "Expanded" : "Collapsed")

            ExpandableContent(isExpanded: configuration.isExpanded) {
                configuration.content
                    .padding(.top, Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Subtle secondary button.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ActionButtonBody(configuration: configuration, fill: Theme.Palette.surface, foreground: Theme.Palette.accent)
    }
}

/// Filled, full-width button for irreversible actions.
struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ActionButtonBody(configuration: configuration, fill: Theme.Palette.destructiveFill, foreground: .white)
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

/// Shared view modifiers.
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
