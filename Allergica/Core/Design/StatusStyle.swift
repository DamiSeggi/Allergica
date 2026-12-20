import SwiftUI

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
