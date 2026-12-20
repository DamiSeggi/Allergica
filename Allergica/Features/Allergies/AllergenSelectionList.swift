import SwiftUI

/// Searchable list of all allergens, shared by onboarding and the Allergies tab.
struct AllergenSelectionList: View {
    @Environment(AllergyStore.self) private var store
    @State private var query = ""
    @State private var expandedKeys: Set<String> = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var results: [Allergen] {
        AllergenCatalog.all.filter { $0.matches(query) }
    }

    var body: some View {
        Group {
            if results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                list
            }
        }
        .background(Theme.Palette.background)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search allergens")
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .alert("Couldn't save", isPresented: saveErrorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = store.saveErrorMessage { Text(message) }
        }
    }

    // MARK: - Subviews

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(results) { allergen in
                    AllergenRow(
                        allergen: allergen,
                        isOn: binding(for: allergen),
                        types: allergen.visibleChildren(for: query),
                        isExpanded: isExpanded(allergen),
                        onToggleExpand: { toggleExpanded(allergen) },
                        isTypeSelected: { store.isSelected($0, of: allergen) },
                        onToggleType: { type in
                            let newValue = !store.isSelected(type, of: allergen)
                            Task { await store.setSelected(type, of: allergen, newValue) }
                        }
                    )

                    if allergen.id != results.last?.id {
                        HairlineDivider()
                            .padding(.leading, Theme.Spacing.md + AllergenIcon.size + Theme.Spacing.md)
                    }
                }
            }
            .background(Theme.Palette.background, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(Theme.Palette.separator, lineWidth: 1)
            )
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - State

    private var saveErrorBinding: Binding<Bool> {
        Binding(
            get: { store.saveErrorMessage != nil },
            set: { if !$0 { store.saveErrorMessage = nil } }
        )
    }

    private func binding(for allergen: Allergen) -> Binding<Bool> {
        Binding(
            get: { store.isSelected(allergen) },
            set: { newValue in
                Task { await store.setSelected(allergen, newValue) }
            }
        )
    }

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func isExpanded(_ allergen: Allergen) -> Bool {
        guard !allergen.children.isEmpty else { return false }
        // A search match inside the sub-types expands the group.
        if isSearching, !allergen.matchesSelf(query) { return true }
        return expandedKeys.contains(allergen.key)
    }

    private func toggleExpanded(_ allergen: Allergen) {
        withAnimation(Theme.Motion.resolved(Theme.Motion.disclosure, reduceMotion: reduceMotion)) {
            if expandedKeys.contains(allergen.key) {
                expandedKeys.remove(allergen.key)
            } else {
                expandedKeys.insert(allergen.key)
            }
        }
    }
}

// MARK: - Rows

/// One allergen with its toggle and, if it has sub-types, an expandable list of them.
private struct AllergenRow: View {
    let allergen: Allergen
    @Binding var isOn: Bool
    let types: [Allergen]
    let isExpanded: Bool
    let onToggleExpand: () -> Void
    let isTypeSelected: (Allergen) -> Bool
    let onToggleType: (Allergen) -> Void

    private var hasTypes: Bool { !allergen.children.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                if hasTypes {
                    Button(action: onToggleExpand) {
                        HStack(spacing: Theme.Spacing.sm) {
                            title
                            Spacer(minLength: 0)
                            chevron
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(NoHighlightButtonStyle())
                    .accessibilityHint(isExpanded ? "Hides specific types" : "Shows specific types")
                } else {
                    title
                    Spacer(minLength: 0)
                }

                Toggle(allergen.name, isOn: $isOn)
                    .labelsHidden()
            }

            if !types.isEmpty {
                ExpandableContent(isExpanded: isExpanded) {
                    FlowLayout {
                        ForEach(types) { type in
                            TypeChip(
                                title: type.name,
                                isSelected: isTypeSelected(type),
                                action: { onToggleType(type) }
                            )
                        }
                    }
                    .padding(.top, Theme.Spacing.md)
                    .padding(.leading, AllergenIcon.size + Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var title: some View {
        HStack(spacing: Theme.Spacing.md) {
            AllergenIcon(emoji: allergen.icon)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(allergen.name)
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

    /// Placed directly left of the toggle, at the same position in every row.
    private var chevron: some View {
        Image(systemName: "chevron.down")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.Palette.secondaryText)
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
            .accessibilityHidden(true)
            .frame(width: 20)
            .padding(.trailing, Theme.Spacing.md)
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
                .background(Capsule().fill(isSelected ? Theme.Palette.accent : Theme.Palette.surface))
                .overlay(Capsule().stroke(isSelected ? Color.clear : Theme.Palette.separator, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Emoji tile shown next to an allergen name.
private struct AllergenIcon: View {
    static let size: CGFloat = 36
    let emoji: String?

    var body: some View {
        Text(emoji ?? "")
            .font(.title3)
            .frame(width: Self.size, height: Self.size)
            .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.small))
            .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack {
        AllergenSelectionList()
    }
    .environment(AllergyStore())
}
