import SwiftUI

/// Shared presentation of a reason behind a rating.
extension CompatibilityResult.Reason {
    var text: String {
        switch self {
        case let .contains(key):
            String(localized: "Contains \(AllergenCatalog.inlineName(forKey: key))")
        case let .mayContain(key):
            String(localized: "May contain traces of \(AllergenCatalog.inlineName(forKey: key))")
        case let .unspecifiedType(key):
            String(localized: "Contains \(AllergenCatalog.inlineName(forKey: key)), but the type isn't specified")
        case .incompleteProductData:
            String(localized: "Ingredient or allergen data may be incomplete")
        case .unrecognizedAllergenInfo:
            String(localized: "Some allergen information couldn't be interpreted")
        case .unsupportedIngredientLanguage:
            String(localized: "The ingredients are in a language the app can't read")
        case .readFromPhoto:
            String(localized: "Read from a photo, so words may have been misread or missed")
        }
    }
}

/// Shared presentation of the traffic-light status.
extension CompatibilityStatus {
    var title: LocalizedStringResource {
        switch self {
        case .ok: "OK"
        case .notOK: "Not OK"
        case .uncertain: "Uncertain"
        }
    }

    var color: Color {
        switch self {
        case .ok: Theme.Palette.statusOK
        case .notOK: Theme.Palette.statusNotOK
        case .uncertain: Theme.Palette.statusUncertain
        }
    }

    var symbol: String {
        switch self {
        case .ok: "checkmark.circle.fill"
        case .notOK: "xmark.octagon.fill"
        case .uncertain: "exclamationmark.triangle.fill"
        }
    }
}
