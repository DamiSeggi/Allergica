import Foundation
import Observation
import OSLog
import Supabase

/// A row of the `allergies` table.
private nonisolated struct AllergyRow: Codable, Sendable {
    let allergenKey: String

    enum CodingKeys: String, CodingKey {
        case allergenKey = "allergen_key"
    }
}

/// Holds the user's selected allergens and keeps them in sync with Supabase.
@Observable
final class AllergyStore {
    private(set) var selectedKeys: Set<String> = []
    private(set) var loadState: LoadState = .idle
    /// Set when saving a change failed; shown to the user and cleared on dismiss.
    var saveErrorMessage: LocalizedStringResource?

    private static let table = "allergies"
    /// Name of the copy saved on the device; its presence tells that the app can be opened offline.
    static let cacheName = "allergies"

    private let client = SupabaseProvider.client
    private let cache = OfflineCache.shared
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Allergica", category: "allergies")

    func load() async {
        loadState = .loading
        do {
            let rows: [AllergyRow] = try await client.from(Self.table).select().execute().value
            selectedKeys = Set(rows.map(\.allergenKey))
            persist()
            loadState = .loaded
        } catch {
            logger.error("Loading allergies failed: \(error.localizedDescription)")
            loadState = .failed
        }
    }

    /// Loads the selection saved on the device, so saved products can be rated without a connection.
    func loadFromCache() {
        guard let saved = cache.load(Set<String>.self, named: Self.cacheName) else { return }
        selectedKeys = saved
        loadState = .loaded
    }

    /// Clears all local state, e.g. after the account was deleted.
    func reset() {
        selectedKeys = []
        loadState = .idle
        cache.remove(Self.cacheName)
    }

    private func persist() {
        cache.save(selectedKeys, named: Self.cacheName)
    }

    func isSelected(_ allergen: Allergen) -> Bool {
        selectedKeys.contains(allergen.key)
    }

    /// Selecting a main allergen covers all its sub-types, so child keys are removed.
    func setSelected(_ allergen: Allergen, _ isSelected: Bool) async {
        var toAdd: Set<String> = []
        var toRemove: Set<String> = []
        if isSelected {
            toAdd.insert(allergen.key)
            toRemove.formUnion(allergen.children.map(\.key))
        } else {
            toRemove.insert(allergen.key)
        }
        toAdd.subtract(selectedKeys)
        toRemove.formIntersection(selectedKeys)
        await apply(add: toAdd, remove: toRemove)
    }

    /// True if the sub-type is selected itself, or implicitly through its selected main allergen.
    func isSelected(_ child: Allergen, of parent: Allergen) -> Bool {
        selectedKeys.contains(parent.key) || selectedKeys.contains(child.key)
    }

    /// Selects or deselects one sub-type. Deselecting while the main allergen is on expands it into the
    /// remaining sub-types; selecting every sub-type collapses them back into the main allergen.
    func setSelected(_ child: Allergen, of parent: Allergen, _ isSelected: Bool) async {
        let childKeys = Set(parent.children.map(\.key))
        var current = selectedKeys.contains(parent.key) ? childKeys : selectedKeys.intersection(childKeys)
        if isSelected {
            current.insert(child.key)
        } else {
            current.remove(child.key)
        }
        let desired: Set<String> = current == childKeys ? [parent.key] : current
        let existing = selectedKeys.intersection(childKeys.union([parent.key]))
        await apply(add: desired.subtracting(existing), remove: existing.subtracting(desired))
    }

    /// Applies the change optimistically and rolls back if the server rejects it.
    private func apply(add: Set<String>, remove: Set<String>) async {
        guard !add.isEmpty || !remove.isEmpty else { return }
        let previous = selectedKeys
        selectedKeys.subtract(remove)
        selectedKeys.formUnion(add)

        do {
            if !remove.isEmpty {
                try await client.from(Self.table)
                    .delete()
                    .in("allergen_key", values: Array(remove))
                    .execute()
            }
            if !add.isEmpty {
                let rows = add.map { AllergyRow(allergenKey: $0) }
                try await client.from(Self.table)
                    .upsert(rows, onConflict: "user_id,allergen_key", ignoreDuplicates: true)
                    .execute()
            }
            persist()
        } catch {
            logger.error("Saving allergy change failed: \(error.localizedDescription)")
            selectedKeys = previous
            saveErrorMessage = "Your change couldn't be saved. Please check your connection and try again."
        }
    }
}
