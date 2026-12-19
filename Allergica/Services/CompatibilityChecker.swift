import Foundation

/// Rates a product against the user's selected allergens.
///
/// Safety rules:
/// - `ok` is only returned when the product data is complete and nothing relevant was found.
/// - Missing, incomplete or unmappable data results in `uncertain`, never `ok`.
/// - A confirmed allergen always results in `notOK`, even if other data is incomplete.
nonisolated struct CompatibilityChecker: Sendable {
    func evaluate(_ product: Product, selectedKeys: Set<String>) -> CompatibilityResult {
        var reasons = allergenReasons(for: product, selectedKeys: selectedKeys)
        reasons.append(contentsOf: dataQualityReasons(for: product))

        let status: CompatibilityStatus = if reasons.contains(where: \.isConfirmedAllergen) {
            .notOK
        } else if reasons.isEmpty {
            .ok
        } else {
            .uncertain
        }
        return CompatibilityResult(status: status, reasons: reasons)
    }

    // MARK: - Allergen matching

    private func allergenReasons(for product: Product, selectedKeys: Set<String>) -> [CompatibilityResult.Reason] {
        let allergenTags = Set(product.allergenTags ?? [])
        let traceTags = Set(product.traceTags)
        let ingredients = product.ingredientsText ?? ""
        var reasons: [CompatibilityResult.Reason] = []

        for allergen in AllergenCatalog.all {
            let isWholeSelected = selectedKeys.contains(allergen.key)
            let selectedTypes = allergen.children.filter { selectedKeys.contains($0.key) }
            guard isWholeSelected || !selectedTypes.isEmpty, let tag = allergen.offTag else { continue }

            if allergenTags.contains(tag) {
                if isWholeSelected {
                    reasons.append(.contains(allergenKey: allergen.key))
                } else {
                    let mentioned = selectedTypes.filter { Self.mentions($0, in: ingredients) }
                    if mentioned.isEmpty {
                        reasons.append(.unspecifiedType(allergenKey: allergen.key))
                    } else {
                        reasons.append(contentsOf: mentioned.map { .contains(allergenKey: $0.key) })
                    }
                }
            } else if traceTags.contains(tag) {
                reasons.append(.mayContain(allergenKey: allergen.key))
            }
        }
        return reasons
    }

    // MARK: - Data quality

    private func dataQualityReasons(for product: Product) -> [CompatibilityResult.Reason] {
        var reasons: [CompatibilityResult.Reason] = []

        let isComplete = product.allergenTags != nil
            && product.hasIngredientsText
            && product.isIngredientsListComplete
        if !isComplete {
            reasons.append(.incompleteProductData)
        }

        let allTags = (product.allergenTags ?? []) + product.traceTags
        if allTags.contains(where: { !$0.hasPrefix("en:") }) {
            reasons.append(.unrecognizedAllergenInfo)
        }
        return reasons
    }

    // MARK: - Text matching

    private static func mentions(_ allergen: Allergen, in text: String) -> Bool {
        allergen.keywords.contains { !TextMatching.ranges(of: $0, in: text).isEmpty }
    }
}

private nonisolated extension CompatibilityResult.Reason {
    var isConfirmedAllergen: Bool {
        if case .contains = self { return true }
        return false
    }
}
