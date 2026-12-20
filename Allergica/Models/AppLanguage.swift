import Foundation

/// The language the user wants the app to use. Takes effect the next time the app starts.
nonisolated enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case german = "de"
    case french = "fr"
    case italian = "it"

    var id: String { rawValue }

    /// The language's name in that language; `nil` for the system setting.
    var nativeName: String? {
        switch self {
        case .system: nil
        case .english: "English"
        case .german: "Deutsch"
        case .french: "Français"
        case .italian: "Italiano"
        }
    }

    /// Stores the choice where iOS reads the app's preferred languages at launch.
    func persist() {
        if self == .system {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([rawValue], forKey: "AppleLanguages")
        }
    }
}
