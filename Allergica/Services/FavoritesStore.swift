import Foundation
import Observation
import OSLog
import Supabase

/// Columns written when a product is marked as a favorite in `favorite_products`.
private nonisolated struct FavoriteInsert: Encodable, Sendable {
    let barcode: String
    let productName: String?
    let brand: String?
    let imageURL: String?
    let allergenTags: [String]?
    let traceTags: [String]
    let ingredientsText: String?
    let isIngredientsListComplete: Bool

    init(_ product: Product) {
        barcode = product.barcode
        productName = product.name
        brand = product.brand
        imageURL = product.imageURL?.absoluteString
        allergenTags = product.allergenTags
        traceTags = product.traceTags
        ingredientsText = product.ingredientsText
        isIngredientsListComplete = product.isIngredientsListComplete
    }

    /// `created_at` is not written; the database sets it.
    enum CodingKeys: String, CodingKey {
        case barcode
        case productName = "product_name"
        case brand
        case imageURL = "image_url"
        case allergenTags = "allergen_tags"
        case traceTags = "trace_tags"
        case ingredientsText = "ingredients_text"
        case isIngredientsListComplete = "ingredients_complete"
    }
}

/// Holds the user's favorite products and keeps them in sync with Supabase.
@Observable
final class FavoritesStore {
    private static let table = "favorite_products"
    private static let cacheName = "favorites"
    private static let updateFailedMessage: LocalizedStringResource =
        "Your favorites couldn't be updated. Please try again."

    private(set) var favorites: [FavoriteProduct] = []
    /// Set when changing a favorite failed; shown to the user and cleared on dismiss.
    var saveErrorMessage: LocalizedStringResource?

    private let client = SupabaseProvider.client
    private let cache = OfflineCache.shared
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Allergica", category: "favorites")

    func isFavorite(barcode: String) -> Bool {
        favorites.contains { $0.barcode == barcode }
    }

    func load() async {
        do {
            favorites = try await client.from(Self.table)
                .select()
                .order("created_at", ascending: false)
                .execute()
                .value
            persist()
        } catch {
            logger.error("Loading favorites failed: \(error.localizedDescription)")
            // Without favorites on screen, the copy saved on the device is shown instead.
            if favorites.isEmpty {
                restoreFromCache()
            }
        }
    }

    private func restoreFromCache() {
        guard let saved = cache.load([FavoriteProduct].self, named: Self.cacheName) else { return }
        favorites = saved
    }

    /// Saves the favorites for the offline view.
    private func persist() {
        cache.save(favorites, named: Self.cacheName)
    }

    /// Clears all local state, e.g. after the account was deleted.
    func reset() {
        favorites = []
        cache.remove(Self.cacheName)
    }

    /// Adds or removes the product right away, so the change can be animated, then syncs it with the
    /// server. The change is reverted if that request fails.
    func toggle(_ product: Product) {
        if let index = favorites.firstIndex(where: { $0.barcode == product.barcode }) {
            let favorite = favorites.remove(at: index)
            persist()
            Task { await removeOnServer(favorite, previousIndex: index) }
        } else {
            favorites.insert(FavoriteProduct(product: product), at: 0)
            persist()
            Task { await addOnServer(product) }
        }
    }

    private func addOnServer(_ product: Product) async {
        do {
            try await client.from(Self.table)
                .upsert(FavoriteInsert(product), onConflict: "user_id,barcode", ignoreDuplicates: true)
                .execute()
        } catch {
            logger.error("Adding favorite failed: \(error.localizedDescription)")
            favorites.removeAll { $0.barcode == product.barcode }
            persist()
            saveErrorMessage = Self.updateFailedMessage
        }
    }

    private func removeOnServer(_ favorite: FavoriteProduct, previousIndex: Int) async {
        do {
            try await client.from(Self.table)
                .delete()
                .eq("barcode", value: favorite.barcode)
                .execute()
        } catch {
            logger.error("Removing favorite failed: \(error.localizedDescription)")
            favorites.insert(favorite, at: min(previousIndex, favorites.count))
            persist()
            saveErrorMessage = Self.updateFailedMessage
        }
    }
}
