import SwiftUI

/// Searchable list of all allergens, shared by onboarding and the Allergies tab.
/// With a header, the list starts with it and the search field scrolls along below it; without one, the search
/// field is the system search bar.
struct AllergenSelectionList<Header: View>: View {
    @Environment(AllergyStore.self) private var store
    @Environment(NetworkMonitor.self) private var network
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var query = ""
    @State private var expandedKeys: Set<String> = []

    private let header: Header
    private let searchesInline: Bool

    init(@ViewBuilder header: () -> Header) {
        self.header = header()
        searchesInline = true
    }

    /// A group with the allergens to show for the query. A query that matches the group itself, such as "fruit",
    /// shows all its allergens.
    private struct GroupResult: Identifiable {
        let group: AllergenCatalog.Group
        let allergens: [Allergen]
        let isGroupMatch: Bool

        var id: String { group.id }
    }

    private var results: [GroupResult] {
        AllergenCatalog.groups.compactMap { group in
            let isGroupMatch = group.matches(query)
            let allergens = isGroupMatch ? group.allergens : group.allergens.filter { $0.matches(query) }
            return allergens.isEmpty ? nil : GroupResult(group: group, allergens: allergens, isGroupMatch: isGroupMatch)
        }
    }

    var body: some View {
        if searchesInline {
            content
        } else {
            content.searchable(
                text: $query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search allergens"
            )
        }
    }

    private var content: some View {
        Group {
            if results.isEmpty, !searchesInline {
                ContentUnavailableView.search(text: query)
            } else {
                list
            }
        }
        .background(Theme.Palette.background)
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
            VStack(spacing: Theme.Spacing.md) {
                header
                if searchesInline {
                    AllergenSearchField(text: $query)
                }
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    sections
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
        }
        .cardListMargins()
        .scrollDismissesKeyboard(.interactively)
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            ForEach(results) { entry in
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(entry.group.title)
                        .font(.headline)
                        .foregroundStyle(Theme.Palette.secondaryText)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .accessibilityAddTraits(.isHeader)
                    cards(
                        entry.allergens,
                        tint: Theme.Palette.groupTint(entry.group.id),
                        showsAllTypes: entry.isGroupMatch
                    )
                }
            }
        }
        // The selection is saved online, so without a connection it can only be looked at. The buttons use
        // a style without its own dimming, and the list is dimmed as one layer, so overlapping parts such as
        // the ring and the filling of a selection mark keep the same color.
        .disabled(!network.isOnline)
        .compositingGroup()
        .opacity(network.isOnline ? 1 : Theme.Opacity.disabled)
    }

    private func cards(_ allergens: [Allergen], tint: Color, showsAllTypes: Bool) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(allergens) { allergen in
                AllergenRow(
                    allergen: allergen,
                    tint: tint,
                    isOn: binding(for: allergen),
                    types: showsAllTypes ? allergen.children : allergen.visibleChildren(for: query),
                    isExpanded: isExpanded(allergen, showsAllTypes: showsAllTypes),
                    onToggleExpand: { toggleExpanded(allergen) },
                    isTypeSelected: { store.isSelected($0, of: allergen) },
                    onToggleType: { type in
                        let newValue = !store.isSelected(type, of: allergen)
                        Task { await store.setSelected(type, of: allergen, newValue) }
                    }
                )
            }
        }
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

    private func isExpanded(_ allergen: Allergen, showsAllTypes: Bool) -> Bool {
        guard !allergen.children.isEmpty else { return false }
        // A search match inside the sub-types expands the group.
        if isSearching, !showsAllTypes, !allergen.matchesSelf(query) { return true }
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

extension AllergenSelectionList where Header == EmptyView {
    init() {
        header = EmptyView()
        searchesInline = false
    }
}

#Preview {
    NavigationStack {
        AllergenSelectionList()
    }
    .environment(AllergyStore())
    .environment(NetworkMonitor())
}
