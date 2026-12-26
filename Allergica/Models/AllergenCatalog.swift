import Foundation

/// The fixed allergen list: the 14 EU main allergens, with sub-types where useful, followed by further allergens.
nonisolated enum AllergenCatalog {
    /// The main allergens followed by the further ones.
    static let all: [Allergen] = main + more
}
