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
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : Theme.Opacity.disabled)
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

/// Shared view modifiers.
extension View {
    /// Space above the first and below the last card of a scrolling list of cards.
    func cardListMargins() -> some View {
        contentMargins(.top, Theme.Spacing.sm, for: .scrollContent)
            .contentMargins(.bottom, Theme.Spacing.md, for: .scrollContent)
    }

    /// Plain list on the screen background whose rows are cards with a gap between them.
    func cardList() -> some View {
        listStyle(.plain)
            .listRowSpacing(Theme.Spacing.sm)
            .cardListMargins()
            .scrollContentBackground(.hidden)
            .background(Theme.Palette.background)
    }

    /// Row of a `cardList`: no separator, background or inset of its own.
    func cardListRow() -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
    }

    /// Symbol of an icon-only button: sized like a title, in the given color, with a tap target of at least 44 pt.
    func iconButtonLabel(color: Color) -> some View {
        font(.title3)
            .foregroundStyle(color)
            .frame(minWidth: Theme.Size.minimumTapTarget, minHeight: Theme.Size.minimumTapTarget)
            .contentShape(Rectangle())
    }

    /// Light wash of a color behind the content, used for rating-colored areas.
    func tinted(_ color: Color, cornerRadius: CGFloat) -> some View {
        background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: cornerRadius))
    }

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
