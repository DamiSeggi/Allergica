import SwiftUI

/// History tab: previous scans with sorting, re-check and deletion.
struct HistoryView: View {
    /// Called after a re-opened result is closed with "Scan another product".
    var onScanAnother: () -> Void = {}

    @Environment(HistoryStore.self) private var history
    @Environment(AllergyStore.self) private var allergies
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scanChecker = ScanChecker()
    @State private var isChecking = false
    @State private var openRowID: UUID?
    @State private var reopenedOutcome: ScanOutcome?
    @State private var sortOrder: HistorySortOrder = .newestFirst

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
                    if !history.entries.isEmpty {
                        ToolbarItem(placement: .topBarTrailing) { sortMenu }
                    }
                }
                .overlay { if isChecking { LoadingOverlay(title: "Checking product…") } }
        }
        .task { await history.load() }
        // The sort order applies to one visit; leaving the tab restores the default.
        .onDisappear { sortOrder = .newestFirst }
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
        .alert("Couldn't delete", isPresented: deleteErrorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = history.deleteErrorMessage { Text(message) }
        }
    }

    // MARK: - Content

    @ViewBuilder private var content: some View {
        if history.entries.isEmpty {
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
        } else {
            list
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

    private var sortedEntries: [HistoryEntry] {
        sortOrder.sorted(history.entries) { $0.currentStatus(selectedKeys: allergies.selectedKeys) }
    }

    private var list: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(sortedEntries) { entry in
                    SwipeToDeleteRow(id: entry.id, openRowID: $openRowID) {
                        withAnimation(Theme.Motion.resolved(Theme.Motion.standard, reduceMotion: reduceMotion)) {
                            history.delete(entry)
                        }
                    } content: {
                        Button {
                            handleTap(on: entry)
                        } label: {
                            HistoryRow(entry: entry, status: entry.currentStatus(selectedKeys: allergies.selectedKeys))
                                .padding(.horizontal, Theme.Spacing.md)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
            }
            .listStyle(.plain)
            .listRowSpacing(Theme.Spacing.sm)
            .cardListMargins()
            .scrollContentBackground(.hidden)
            .background(Theme.Palette.background)
            .refreshable { await history.load() }
            .disabled(isChecking)
            .onScrollPhaseChange { _, phase in
                if phase == .interacting {
                    openRowID = nil
                }
            }
            .onChange(of: sortOrder) {
                if let first = sortedEntries.first {
                    withAnimation(Theme.Motion.resolved(Theme.Motion.scroll, reduceMotion: reduceMotion)) {
                        proxy.scrollTo(first.id, anchor: .top)
                    }
                }
            }
        }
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

// MARK: - Row

/// One scan in the history list, as a card. At accessibility text sizes its parts stack vertically.
private struct HistoryRow: View {
    let entry: HistoryEntry
    let status: CompatibilityStatus

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isStacked: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))

        layout {
            ProductThumbnail(
                url: entry.imageURL,
                size: Theme.Size.thumbnailSmall,
                backgroundColor: Theme.Palette.background
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(entry.productName ?? String(localized: "Unknown product"))
                    .font(.headline)
                    .foregroundStyle(Theme.Palette.navy)
                    .lineLimit(isStacked ? nil : 2)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Theme.Palette.secondaryText)
                    .lineLimit(isStacked ? nil : 2)
            }

            if !isStacked {
                Spacer(minLength: Theme.Spacing.sm)
            }

            StatusMark(status: status)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        let date = entry.scannedAt.formatted(.relative(presentation: .named, unitsStyle: .wide))
        if let brand = entry.brand {
            return "\(brand) · \(date)"
        }
        return date
    }
}

/// Status symbol with its title in the color of the rating: below the symbol, or beside it at accessibility text sizes.
private struct StatusMark: View {
    private static let minimumWidth: CGFloat = 56

    let status: CompatibilityStatus

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isInline: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        let layout = isInline
            ? AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(VStackLayout(spacing: Theme.Spacing.xxs))

        layout {
            Image(systemName: status.symbol)
                .font(.title2)
            Text(status.title)
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(status.color)
        .frame(minWidth: isInline ? nil : Self.minimumWidth)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HistoryView()
        .environment(HistoryStore())
        .environment(AllergyStore())
}
