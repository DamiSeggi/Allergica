import SwiftUI

/// Card for one allergen with its selection mark and, if it has sub-types, an expandable list of them.
struct AllergenRow: View {
    let allergen: Allergen
    /// Tile color behind the illustration, the color of the allergen's group.
    let tint: Color
    @Binding var isOn: Bool
    let types: [Allergen]
    let isExpanded: Bool
    let onToggleExpand: () -> Void
    let isTypeSelected: (Allergen) -> Bool
    let onToggleType: (Allergen) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var hasTypes: Bool { !allergen.children.isEmpty }

    /// At least one sub-type is selected while the main allergen itself is not.
    private var hasSelectedTypes: Bool {
        !isOn && allergen.children.contains(where: isTypeSelected)
    }

    private var isHighlighted: Bool { isOn || hasSelectedTypes }

    /// The decorative icon makes way for the text at accessibility text sizes.
    private var showsIcon: Bool { !dynamicTypeSize.isAccessibilitySize }

    /// A card with sub-types expands them on tap; one without selects the allergen directly.
    private var titleAction: () -> Void {
        hasTypes ? onToggleExpand : { isOn.toggle() }
    }

    private var titleHint: LocalizedStringKey {
        guard hasTypes else { return "" }
        return isExpanded ? "Hides specific types" : "Shows specific types"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Button(action: titleAction) {
                    HStack(spacing: Theme.Spacing.sm) {
                        title
                        Spacer(minLength: 0)
                        if hasTypes {
                            chevron
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(NoHighlightButtonStyle())
                .accessibilityHint(titleHint)
                // Without sub-types the selection mark carries the same action.
                .accessibilityHidden(!hasTypes)

                SelectionMark(name: allergen.name, isOn: $isOn, hasSelectedTypes: hasSelectedTypes)
            }

            if !types.isEmpty {
                ExpandableContent(isExpanded: isExpanded) {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(types) { type in
                            TypeChip(
                                title: type.name,
                                isSelected: isTypeSelected(type),
                                action: { onToggleType(type) }
                            )
                        }
                    }
                    .padding(.top, Theme.Spacing.md)
                    .padding(.leading, showsIcon ? AllergenIcon.size + Theme.Spacing.md : 0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isHighlighted ? Theme.Palette.selectedFill : Theme.Palette.surface,
            in: RoundedRectangle(cornerRadius: Theme.Radius.card)
        )
        .animation(Theme.Motion.resolved(Theme.Motion.selection, reduceMotion: reduceMotion), value: isHighlighted)
    }

    private var title: some View {
        HStack(spacing: Theme.Spacing.md) {
            if showsIcon {
                AllergenIcon(name: allergen.icon, tint: tint)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(allergen.name)
                    .font(.headline)
                    .foregroundStyle(Theme.Palette.navy)
                if let detail = allergen.detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Theme.Palette.secondaryText)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.down")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.Palette.secondaryText)
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
            .accessibilityHidden(true)
            .frame(width: Theme.Size.disclosureIndicator)
    }
}

/// Round selection mark: a ring that fills with a check mark when the allergen is selected.
/// A minus shows that only some of its types are selected.
private struct SelectionMark: View {
    let name: String
    @Binding var isOn: Bool
    let hasSelectedTypes: Bool

    private static let diameter: CGFloat = 28
    /// Scale of the filling and the symbol while hidden, so they grow in instead of just fading.
    private static let hiddenScale: CGFloat = 0.4

    private var isFilled: Bool { isOn || hasSelectedTypes }

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            ZStack {
                // The ring stays visible, only its color changes.
                Circle()
                    .strokeBorder(
                        isFilled ? Theme.Palette.accent : Theme.Palette.secondaryText.opacity(0.5),
                        lineWidth: 2
                    )
                Circle()
                    .fill(Theme.Palette.accent)
                    .scaleEffect(isFilled ? 1 : Self.hiddenScale)
                    .opacity(isFilled ? 1 : 0)
                Image(systemName: hasSelectedTypes ? "minus" : "checkmark")
                    .font(.footnote.weight(.heavy))
                    .foregroundStyle(.white)
                    .scaleEffect(isFilled ? 1 : Self.hiddenScale)
                    .opacity(isFilled ? 1 : 0)
            }
            .frame(width: Self.diameter, height: Self.diameter)
            .frame(minWidth: Theme.Size.minimumTapTarget, minHeight: Theme.Size.minimumTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(NoHighlightButtonStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityLabel(name)
        .accessibilityValue(hasSelectedTypes ? "Some types selected" : "")
        .accessibilityAddTraits(.isToggle)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Small selectable pill for a specific allergen type.
private struct TypeChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.compact)
                .foregroundStyle(isSelected ? Color.white : Theme.Palette.navy)
                .background(Capsule().fill(isSelected ? Theme.Palette.accent : Theme.Palette.background))
        }
        .buttonStyle(NoHighlightButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Tile with the food illustration shown next to an allergen name.
private struct AllergenIcon: View {
    static let size: CGFloat = 40
    let name: String?
    let tint: Color

    /// Share of the tile left free around the illustration.
    private static let inset = 0.12

    var body: some View {
        ZStack {
            if let name {
                Image(name)
                    .resizable()
                    .scaledToFit()
                    .padding(Self.size * Self.inset)
            }
        }
        .frame(width: Self.size, height: Self.size)
        .background(tint, in: RoundedRectangle(cornerRadius: Theme.Radius.small))
        .accessibilityHidden(true)
    }
}
