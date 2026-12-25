import Foundation

/// Traffic-light outcome of checking a product against the user's allergies.
nonisolated enum CompatibilityStatus: String, Codable, Equatable, Sendable {
    case ok
    case notOK = "not_ok"
    case uncertain
}

/// Outcome of a compatibility check together with the reasons behind it.
nonisolated struct CompatibilityResult: Equatable, Sendable {
    enum Reason: Equatable, Sendable {
        /// The product contains the allergen (or sub-type) with the given key.
        case contains(allergenKey: String)
        /// The product may contain traces of the allergen.
        case mayContain(allergenKey: String)
        /// The allergen is present, but its specific type cannot be determined.
        case unspecifiedType(allergenKey: String)
        /// Ingredient or allergen data is missing or not marked as complete.
        case incompleteProductData
        /// The source lists allergen tags that could not be mapped.
        case unrecognizedAllergenInfo
        /// The ingredient text is in a language without allergen word lists, so it can not rule out an allergen.
        case unsupportedIngredientLanguage
        /// The ingredients were read from a photo, so words may have been misread or missed.
        case readFromPhoto
    }

    let status: CompatibilityStatus
    let reasons: [Reason]

    /// Allergen keys that caused the status, without duplicates, in order of appearance.
    var triggeredAllergenKeys: [String] {
        var seen: Set<String> = []
        return reasons.compactMap { reason in
            switch reason {
            case let .contains(key), let .mayContain(key), let .unspecifiedType(key):
                seen.insert(key).inserted ? key : nil
            case .incompleteProductData, .unrecognizedAllergenInfo, .unsupportedIngredientLanguage, .readFromPhoto:
                nil
            }
        }
    }
}
