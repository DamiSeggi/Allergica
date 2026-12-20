@testable import Allergica
import Foundation
import Testing

struct HistorySortOrderTests {
    private func entry(_ name: String?, status: CompatibilityStatus, daysAgo: Int) -> HistoryEntry {
        HistoryEntry(
            id: UUID(),
            barcode: "3017620422003",
            productName: name,
            brand: nil,
            imageURL: nil,
            status: status,
            triggeredAllergens: [],
            scannedAt: Date(timeIntervalSinceNow: -Double(daysAgo) * 86400),
            allergenTags: nil,
            traceTags: nil,
            ingredientsText: nil,
            isIngredientsListComplete: nil
        )
    }

    private var entries: [HistoryEntry] {
        [
            entry("Banana", status: .ok, daysAgo: 3),
            entry("apple", status: .notOK, daysAgo: 1),
            entry(nil, status: .uncertain, daysAgo: 2),
            entry("Cherry", status: .notOK, daysAgo: 4)
        ]
    }

    private func names(_ order: HistorySortOrder) -> [String?] {
        order.sorted(entries) { $0.status }.map(\.productName)
    }

    @Test func newestFirstOrdersByDateDescending() {
        #expect(names(.newestFirst) == ["apple", nil, "Banana", "Cherry"])
    }

    @Test func oldestFirstOrdersByDateAscending() {
        #expect(names(.oldestFirst) == ["Cherry", "Banana", nil, "apple"])
    }

    @Test func statusPutsNotOKFirstAndOKLast() {
        #expect(names(.statusSeverity) == ["apple", "Cherry", nil, "Banana"])
    }

    @Test func nameIgnoresCaseAndPutsUnnamedEntriesLast() {
        #expect(names(.nameAscending) == ["apple", "Banana", "Cherry", nil])
    }

    @Test func statusUsesTheProvidedRatingInsteadOfTheStoredOne() {
        let sorted = HistorySortOrder.statusSeverity.sorted(entries) { $0.productName == "Banana" ? .notOK : .ok }
        #expect(sorted.first?.productName == "Banana")
    }
}
