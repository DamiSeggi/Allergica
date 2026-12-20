import Foundation

/// Ways to order the scan history.
nonisolated enum HistorySortOrder: String, CaseIterable, Identifiable, Sendable {
    case newestFirst
    case oldestFirst
    case statusSeverity
    case nameAscending

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .newestFirst: "Newest first"
        case .oldestFirst: "Oldest first"
        case .statusSeverity: "Status (Not OK first)"
        case .nameAscending: "Name (A–Z)"
        }
    }

    var systemImage: String {
        switch self {
        case .newestFirst: "arrow.down"
        case .oldestFirst: "arrow.up"
        case .statusSeverity: "exclamationmark.triangle"
        case .nameAscending: "textformat"
        }
    }

    /// Orders entries; ties fall back to the newest scan first. Entries without a name come last
    /// when sorting by name. `status` returns the rating shown for an entry.
    func sorted(_ entries: [HistoryEntry], status: (HistoryEntry) -> CompatibilityStatus) -> [HistoryEntry] {
        switch self {
        case .newestFirst:
            entries.sorted { $0.scannedAt > $1.scannedAt }
        case .oldestFirst:
            entries.sorted { $0.scannedAt < $1.scannedAt }
        case .statusSeverity:
            entries.sorted {
                let lhs = Self.severity(status($0)), rhs = Self.severity(status($1))
                return lhs == rhs ? $0.scannedAt > $1.scannedAt : lhs < rhs
            }
        case .nameAscending:
            entries.sorted {
                switch ($0.productName, $1.productName) {
                case let (lhs?, rhs?):
                    let order = lhs.localizedStandardCompare(rhs)
                    return order == .orderedSame ? $0.scannedAt > $1.scannedAt : order == .orderedAscending
                case (_?, nil): return true
                case (nil, _?): return false
                case (nil, nil): return $0.scannedAt > $1.scannedAt
                }
            }
        }
    }

    private static func severity(_ status: CompatibilityStatus) -> Int {
        switch status {
        case .notOK: 0
        case .uncertain: 1
        case .ok: 2
        }
    }
}
