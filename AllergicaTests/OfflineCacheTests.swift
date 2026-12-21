@testable import Allergica
import Foundation
import Testing

struct OfflineCacheTests {
    private func makeCache() -> OfflineCache {
        OfflineCache(directory: FileManager.default.temporaryDirectory.appending(path: UUID().uuidString))
    }

    @Test func savedValueIsLoaded() {
        let cache = makeCache()
        cache.save(["milk", "egg"], named: "allergies")
        #expect(cache.load([String].self, named: "allergies") == ["milk", "egg"])
    }

    @Test func savedCopyIsExcludedFromBackups() throws {
        let cache = makeCache()
        cache.save(1, named: "a")
        let values = try cache.directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }

    @Test func missingValueIsNil() {
        #expect(makeCache().load([String].self, named: "history") == nil)
    }

    @Test func unreadableFileIsNil() {
        let cache = makeCache()
        cache.save(["milk"], named: "history")
        #expect(cache.load(Int.self, named: "history") == nil)
    }

    @Test func removedValuesAreGone() {
        let cache = makeCache()
        cache.save(1, named: "a")
        cache.save(2, named: "b")
        cache.remove("a")
        #expect(!cache.contains("a"))
        #expect(cache.contains("b"))

        cache.removeAll()
        #expect(!cache.contains("b"))
    }

    @Test func historyEntryKeepsAllFieldsThroughTheCache() {
        let cache = makeCache()
        let entry = HistoryEntry(
            id: UUID(),
            barcode: "123",
            productName: "Bar",
            brand: "Brand",
            imageURL: URL(string: "https://example.com/a.jpg"),
            status: .notOK,
            triggeredAllergens: ["milk"],
            scannedAt: Date(timeIntervalSince1970: 1_700_000_000),
            allergenTags: ["en:milk"],
            traceTags: ["en:nuts"],
            ingredientsText: "milk",
            isIngredientsListComplete: true
        )
        cache.save([entry], named: "history")
        #expect(cache.load([HistoryEntry].self, named: "history") == [entry])
    }
}
