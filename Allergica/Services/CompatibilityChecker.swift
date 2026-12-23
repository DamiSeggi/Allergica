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
        let text = IngredientTerms.split(product.ingredientsText ?? "")
        let facts = AllergenFacts(
            allergenTags: Set(product.allergenTags ?? []),
            traceTags: Set(product.traceTags),
            ingredients: text.ingredients,
            traceStatements: text.traces
        )
        return AllergenCatalog.all.flatMap { reasons(for: $0, selectedKeys: selectedKeys, facts: facts) }
    }

    /// What the product data says about allergens.
    private struct AllergenFacts {
        let allergenTags: Set<String>
        let traceTags: Set<String>
        /// The ingredient text without its trace statements.
        let ingredients: String
        let traceStatements: String
    }

    /// The reasons for one allergen. A tag is the declared information, and the ingredient text is a second source
    /// for what a tag misses. A mention in a trace statement of the text counts like a trace tag. With only some
    /// sub-types selected, a tag without a mention in the text can not tell whether the selected types are in the
    /// product.
    private func reasons(
        for allergen: Allergen,
        selectedKeys: Set<String>,
        facts: AllergenFacts
    ) -> [CompatibilityResult.Reason] {
        let isWholeSelected = selectedKeys.contains(allergen.key)
        let selectedTypes = allergen.children.filter { selectedKeys.contains($0.key) }
        guard isWholeSelected || !selectedTypes.isEmpty else { return [] }

        let isTagged = allergen.offTag.map(facts.allergenTags.contains) ?? false
        if isWholeSelected {
            if isTagged || IngredientTerms.text(facts.ingredients, mentions: allergen) {
                return [.contains(allergenKey: allergen.key)]
            }
        } else {
            let mentioned = selectedTypes.filter { IngredientTerms.text(facts.ingredients, mentions: $0) }
            if !mentioned.isEmpty {
                return mentioned.map { .contains(allergenKey: $0.key) }
            }
            if isTagged {
                return [.unspecifiedType(allergenKey: allergen.key)]
            }
        }
        let hasTraceTag = allergen.offTag.map(facts.traceTags.contains) ?? false
        let tracedTypes = isWholeSelected ? [allergen] : selectedTypes
        let hasTraceMention = tracedTypes.contains { IngredientTerms.text(facts.traceStatements, mentions: $0) }
        return hasTraceTag || hasTraceMention ? [.mayContain(allergenKey: allergen.key)] : []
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
}

private nonisolated extension CompatibilityResult.Reason {
    var isConfirmedAllergen: Bool {
        if case .contains = self { return true }
        return false
    }
}
