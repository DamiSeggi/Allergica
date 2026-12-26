import Foundation

/// Remembers the status of stored products for the current allergy selection. Rating a product searches its
/// ingredient text for every selected allergen, which takes too long to repeat for each row whenever a list is drawn.
final class RatingCache {
    private var selectedKeys: Set<String> = []
    private var statuses: [Product: CompatibilityStatus] = [:]

    /// The status of the product; it is rated once for each allergy selection. A product with different data
    /// is a different key, so changed data is rated again.
    func status(of product: Product, selectedKeys: Set<String>) -> CompatibilityStatus {
        if selectedKeys != self.selectedKeys {
            self.selectedKeys = selectedKeys
            statuses.removeAll()
        }
        if let status = statuses[product] {
            return status
        }
        let status = CompatibilityChecker().evaluate(product, selectedKeys: selectedKeys).status
        statuses[product] = status
        return status
    }
}
