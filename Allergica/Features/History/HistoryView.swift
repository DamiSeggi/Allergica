import SwiftUI

/// History tab: previous scans and favorites, with search, sorting, re-check and deletion.
struct HistoryView: View {
    /// Called after a re-opened result is closed with "Scan another product".
    var onScanAnother: () -> Void = {}

    private enum Scope: Hashable {
        case all
        case favorites
    }

    @Environment(HistoryStore.self) private var history
    @Environment(AllergyStore.self) private var allergies
    @Environment(FavoritesStore.self) private var favorites
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scanChecker = ScanChecker()
    @State private var isChecking = false
    @State private var openRowID: UUID?
    @State private var reopenedOutcome: ScanOutcome?
    @State private var sortOrder: HistorySortOrder = .newestFirst
    @State private var scope: Scope = .all
    @State private var query = ""

    var body: some View {
        NavigationStack {
            content
                .animation(
                    Theme.Motion.resolved(Theme.Motion.standard, reduceMotion: reduceMotion),
                    value: history.entries.isEmpty
                )
                .navigationTitle("History")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if scope == .all, !history.entries.isEmpty {
                        ToolbarItem(placement: .topBarTrailing) { sortMenu }
                    }
                }
                .overlay { if isChecking { LoadingOverlay(title: "Checking product…") } }
        }
        .task { await history.load() }
        // The view settings apply to one visit; leaving the tab restores the defaults.
        .onDisappear {
            sortOrder = .newestFirst
            scope = .all
            query = ""
        }
        .sheet(item: $reopenedOutcome) { outcome in
            ScanResultView(
                outcome: outcome,
                onRetry: { Task { await recheck(barcode: barcode(of: outcome)) } },
                onDone: {
                    reopenedOutcome = nil
                    onScanAnother()
                }
            )
        }
        .favoritesErrorAlert(isActive: reopenedOutcome == nil)
        .alert("Couldn't delete", isPresented: deleteErrorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = history.deleteErrorMessage { Text(message) }
        }
    }

    // MARK: - Content

    @ViewBuilder private var content: some View {
        if history.entries.isEmpty, favorites.favorites.isEmpty {
            historyState
        } else {
            VStack(spacing: 0) {
                scopePicker
                scopeContent
            }
            .background(Theme.Palette.background)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search products")
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
        }
    }

    private var scopePicker: some View {
        Picker("Show", selection: $scope) {
            Text("All").tag(Scope.all)
            Text("Favorites").tag(Scope.favorites)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
    }

    @ViewBuilder private var scopeContent: some View {
        switch scope {
        case .all:
            let entries = visibleEntries
            if history.entries.isEmpty {
                historyState
            } else if entries.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                list(of: entries)
            }
        case .favorites:
            if favorites.favorites.isEmpty {
                PlaceholderView(
                    title: "No favorites yet",
                    message: "Tap the heart on a product to keep it here.",
                    systemImage: "heart"
                )
            } else if visibleFavorites.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                FavoritesList(favorites: visibleFavorites) { favorite in
                    Task { await recheck(barcode: favorite.barcode) }
                }
                .disabled(isChecking)
            }
        }
    }

    /// What the history tab shows while there are no scans to list.
    @ViewBuilder private var historyState: some View {
        switch history.loadState {
        case .idle, .loading:
            LoadingView()
        case .failed:
            ErrorStateView(
                title: "Couldn't load your history",
                message: "Please check your connection and try again."
            ) {
                Task { await history.load() }
            }
        case .loaded:
            PlaceholderView(
                title: "No scans yet",
                message: "Products you scan will appear here."
            )
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort by", selection: $sortOrder) {
                ForEach(HistorySortOrder.allCases) { order in
                    Label {
                        Text(order.title)
                    } icon: {
                        Image(systemName: order.systemImage)
                    }
                    .tag(order)
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
    }

    private var visibleEntries: [HistoryEntry] {
        sortOrder.sorted(history.entries) { $0.currentStatus(selectedKeys: allergies.selectedKeys) }
            .filter { TextMatching.matches(query, in: [$0.productName, $0.brand]) }
    }

    private var visibleFavorites: [FavoriteProduct] {
        favorites.favorites.filter { TextMatching.matches(query, in: [$0.productName, $0.brand]) }
    }

    private func list(of entries: [HistoryEntry]) -> some View {
        ScrollViewReader { proxy in
            List {
                ForEach(entries) { entry in
                    SwipeToDeleteRow(id: entry.id, openRowID: $openRowID) {
                        withAnimation(Theme.Motion.resolved(Theme.Motion.standard, reduceMotion: reduceMotion)) {
                            history.delete(entry)
                        }
                    } content: {
                        Button {
                            handleTap(on: entry)
                        } label: {
                            ProductRow(
                                name: entry.productName,
                                subtitle: subtitle(of: entry),
                                imageURL: entry.imageURL,
                                status: entry.currentStatus(selectedKeys: allergies.selectedKeys),
                                isFavorite: favorites.isFavorite(barcode: entry.barcode)
                            )
                        }
                        .buttonStyle(.plain)
                        .favoriteMenu(for: entry.productSnapshot)
                        .padding(.horizontal, Theme.Spacing.md)
                    }
                    .cardListRow()
                }
            }
            .cardList()
            .refreshable {
                async let historyLoad: Void = history.load()
                async let favoritesLoad: Void = favorites.load()
                _ = await (historyLoad, favoritesLoad)
            }
            .disabled(isChecking)
            .onScrollPhaseChange { _, phase in
                if phase == .interacting {
                    openRowID = nil
                }
            }
            .onChange(of: sortOrder) {
                if let first = entries.first {
                    withAnimation(Theme.Motion.resolved(Theme.Motion.scroll, reduceMotion: reduceMotion)) {
                        proxy.scrollTo(first.id, anchor: .top)
                    }
                }
            }
        }
    }

    private func subtitle(of entry: HistoryEntry) -> String {
        let date = entry.scannedAt.formatted(.relative(presentation: .named, unitsStyle: .wide))
        if let brand = entry.brand {
            return "\(brand) · \(date)"
        }
        return date
    }

    // MARK: - Actions

    /// A tap closes a revealed delete button first; otherwise it opens the product.
    private func handleTap(on entry: HistoryEntry) {
        if openRowID != nil {
            openRowID = nil
        } else {
            Task { await recheck(barcode: entry.barcode) }
        }
    }

    /// Re-checks a product so the rating reflects the current allergy selection.
    private func recheck(barcode: String) async {
        guard !isChecking else { return }
        isChecking = true
        reopenedOutcome = nil
        reopenedOutcome = await scanChecker.check(barcode: barcode, selectedKeys: allergies.selectedKeys)
        isChecking = false
    }

    private func barcode(of outcome: ScanOutcome) -> String {
        switch outcome {
        case let .found(product, _): product.barcode
        case let .notFound(barcode), let .lookupFailed(barcode, _): barcode
        }
    }

    private var deleteErrorBinding: Binding<Bool> {
        Binding(
            get: { history.deleteErrorMessage != nil },
            set: { if !$0 { history.deleteErrorMessage = nil } }
        )
    }
}

#Preview {
    HistoryView()
        .environment(HistoryStore())
        .environment(AllergyStore())
        .environment(FavoritesStore())
}
