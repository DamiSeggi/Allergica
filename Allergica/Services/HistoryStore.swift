import Foundation
import Observation
import OSLog
import Supabase

/// Columns written when a scan is stored in `scan_history`.
private nonisolated struct HistoryInsert: Encodable, Sendable {
    let barcode: String
    let productName: String?
    let brand: String?
    let imageURL: String?
    let status: CompatibilityStatus
    let triggeredAllergens: [String]
    let allergenTags: [String]?
    let traceTags: [String]?
    let ingredientsText: String?
    let isIngredientsListComplete: Bool?

    enum CodingKeys: String, CodingKey {
        case barcode
        case productName = "product_name"
        case brand
        case imageURL = "image_url"
        case status
        case triggeredAllergens = "triggered_allergens"
        case allergenTags = "allergen_tags"
        case traceTags = "trace_tags"
        case ingredientsText = "ingredients_text"
        case isIngredientsListComplete = "ingredients_complete"
    }
}

/// Holds the scan history and keeps it in sync with Supabase.
@Observable
final class HistoryStore {
    private static let table = "scan_history"
    private static let cacheName = "history"
    private static let pageSize = 100

    private(set) var entries: [HistoryEntry] = []
    private(set) var loadState: LoadState = .idle
    /// Set when deleting an entry failed; shown to the user and cleared on dismiss.
    var deleteErrorMessage: LocalizedStringResource?

    private let client = SupabaseProvider.client
    private let cache = OfflineCache.shared
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Allergica", category: "history")

    func load() async {
        loadState = .loading
        do {
            let stored: [HistoryEntry] = try await client.from(Self.table)
                .select()
                .order("scanned_at", ascending: false)
                .limit(Self.pageSize)
                .execute()
                .value
            // Entries of products that weren't found, saved by earlier versions, have nothing to show.
            entries = stored.filter(\.hasProductInfo)
            persist()
            loadState = .loaded
        } catch {
            logger.error("Loading history failed: \(error.localizedDescription)")
            // Without a list on screen, the copy saved on the device is shown instead.
            let restored = entries.isEmpty && restoreFromCache()
            loadState = restored || !entries.isEmpty ? .loaded : .failed
        }
    }

    private func restoreFromCache() -> Bool {
        guard let saved = cache.load([HistoryEntry].self, named: Self.cacheName) else { return false }
        entries = saved
        return true
    }

    /// Saves the list for the offline view.
    private func persist() {
        cache.save(entries, named: Self.cacheName)
    }

    /// Clears all local state, e.g. after the account was deleted.
    func reset() {
        entries = []
        loadState = .idle
        cache.remove(Self.cacheName)
    }

    /// Stores a scan of a product with data. Products that weren't found, failed lookups and photos of
    /// ingredients have nothing to show and are not stored.
    func add(_ outcome: ScanOutcome) async {
        guard let row = Self.row(for: outcome) else { return }
        do {
            let saved: HistoryEntry = try await client.from(Self.table)
                .insert(row)
                .select()
                .single()
                .execute()
                .value
            if loadState == .loaded {
                entries.insert(saved, at: 0)
                persist()
            }
        } catch {
            // The scan result stays visible; only the history entry is missing.
            logger.error("Saving history entry failed: \(error.localizedDescription)")
        }
    }

    /// Removes the entry from the list right away, so the change can be animated, then deletes it
    /// on the server. The entry is put back if that request fails.
    func delete(_ entry: HistoryEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries.remove(at: index)
        persist()
        Task { await deleteOnServer(entry, previousIndex: index) }
    }

    private func deleteOnServer(_ entry: HistoryEntry, previousIndex: Int) async {
        do {
            try await client.from(Self.table)
                .delete()
                .eq("id", value: entry.id.uuidString)
                .execute()
        } catch {
            logger.error("Deleting history entry failed: \(error.localizedDescription)")
            entries.insert(entry, at: min(previousIndex, entries.count))
            persist()
            deleteErrorMessage = "The entry couldn't be deleted. Please try again."
        }
    }

    private static func row(for outcome: ScanOutcome) -> HistoryInsert? {
        switch outcome {
        case let .found(product, result):
            HistoryInsert(
                barcode: product.barcode,
                productName: product.name,
                brand: product.brand,
                imageURL: product.imageURL?.absoluteString,
                status: result.status,
                triggeredAllergens: result.triggeredAllergenKeys,
                allergenTags: product.allergenTags,
                traceTags: product.traceTags,
                ingredientsText: product.ingredientsText,
                isIngredientsListComplete: product.isIngredientsListComplete
            )
        case .notFound, .lookupFailed, .ingredientsPhoto:
            nil
        }
    }
}
