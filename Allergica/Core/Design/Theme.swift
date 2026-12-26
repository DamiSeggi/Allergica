import SwiftUI
import UIKit

/// Design tokens for the Allergica look: clean surfaces with blue / navy accents,
/// in a light and a dark variant.
enum Theme {
    enum Palette {
        /// Interactive accent (blue).
        static let accent = Color(light: RGB(0.145, 0.388, 0.922), dark: RGB(0.36, 0.55, 1.0))
        /// Primary text and icon color (dark blue in light mode, near white in dark mode).
        static let navy = Color(light: RGB(0.043, 0.122, 0.267), dark: RGB(0.93, 0.95, 0.98))
        static let background = Color(light: RGB(0.980, 0.984, 0.992), dark: RGB(0.055, 0.055, 0.063))
        static let surface = Color(light: RGB(0.937, 0.945, 0.969), dark: RGB(0.105, 0.105, 0.118))
        static let separator = Color(light: RGB(0.89, 0.91, 0.94), dark: RGB(0.20, 0.20, 0.23))
        static let secondaryText = Color(light: RGB(0.36, 0.42, 0.52), dark: RGB(0.62, 0.63, 0.69))
        /// Fill of a selected card, a light wash of the accent. Opaque, so it blends cleanly with `surface`.
        static let selectedFill = Color(light: RGB(0.880, 0.913, 0.984), dark: RGB(0.092, 0.114, 0.175))

        static let statusOK = Color(light: RGB(0.13, 0.65, 0.36), dark: RGB(0.25, 0.78, 0.48))
        static let statusUncertain = Color(light: RGB(0.96, 0.65, 0.14), dark: RGB(1.0, 0.72, 0.28))
        static let statusNotOK = Color(light: RGB(0.86, 0.21, 0.27), dark: RGB(0.93, 0.32, 0.37))
        /// A barcode without product data has no rating, so it is neutral gray and not a traffic-light color.
        static let statusNotFound = Color(light: RGB(0.40, 0.44, 0.50), dark: RGB(0.64, 0.67, 0.73))

        /// Fill behind white button labels. Identical in both modes so the label contrast stays above 4.5:1.
        static let actionFill = Color(light: RGB(0.145, 0.388, 0.922), dark: RGB(0.145, 0.388, 0.922))
        static let destructiveFill = Color(light: RGB(0.86, 0.21, 0.27), dark: RGB(0.86, 0.21, 0.27))

        /// Soft tile color behind the illustration of an allergen group; an unknown group gets the background.
        static func groupTint(_ groupID: String) -> Color {
            switch groupID {
            case "main": Color(light: RGB(0.867, 0.894, 0.992), dark: RGB(0.16, 0.18, 0.30))
            case "fruit": Color(light: RGB(0.996, 0.871, 0.855), dark: RGB(0.30, 0.17, 0.17))
            case "vegetables": Color(light: RGB(0.855, 0.945, 0.875), dark: RGB(0.14, 0.25, 0.18))
            case "legumes": Color(light: RGB(0.965, 0.918, 0.835), dark: RGB(0.27, 0.22, 0.14))
            case "grains": Color(light: RGB(0.996, 0.945, 0.792), dark: RGB(0.29, 0.25, 0.12))
            case "meat": Color(light: RGB(0.992, 0.847, 0.882), dark: RGB(0.30, 0.15, 0.20))
            case "other": Color(light: RGB(0.906, 0.875, 0.984), dark: RGB(0.22, 0.17, 0.32))
            default: background
            }
        }
    }

    /// Gives navigation and tab bars the same solid background as the screens.
    @MainActor
    static func configureBarAppearance() {
        let background = UIColor(Palette.background)

        let navigation = UINavigationBarAppearance()
        navigation.configureWithOpaqueBackground()
        navigation.backgroundColor = background
        navigation.shadowColor = nil
        UINavigationBar.appearance().standardAppearance = navigation
        UINavigationBar.appearance().scrollEdgeAppearance = navigation
        UINavigationBar.appearance().compactAppearance = navigation

        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = background
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
    }

    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let compact: CGFloat = 6
        static let sm: CGFloat = 8
        static let comfortable: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let card: CGFloat = 16
        static let button: CGFloat = 14
        static let small: CGFloat = 12
        static let camera: CGFloat = 24
    }

    enum Opacity {
        /// Controls that can't be used right now.
        static let disabled = 0.5
    }

    enum Size {
        static let heroIcon: CGFloat = 56
        static let thumbnailSmall: CGFloat = 52
        static let thumbnailLarge: CGFloat = 72
        static let onboardingLogo: CGFloat = 72
        static let shareLogo: CGFloat = 40
        static let splashLogo: CGFloat = 120
        static let emptyStateLogo: CGFloat = 80
        static let swipeButton: CGFloat = 68
        static let shutterButton: CGFloat = 72
        static let shutterRing: CGFloat = 4
        static let swipeCircle: CGFloat = 52
        static let minimumTapTarget: CGFloat = 44
        static let disclosureIndicator: CGFloat = 20
        /// Width of thin separator lines and outlines.
        static let hairline: CGFloat = 1
    }

    enum Motion {
        static let standard = Animation.easeInOut(duration: 0.3)
        static let disclosure = Animation.easeInOut(duration: 0.35)
        static let scroll = Animation.easeInOut(duration: 0.4)
        static let selection = Animation.snappy(duration: 0.2)
        static let swipe = Animation.snappy(duration: 0.25)
        static let swipeDrag = Animation.interactiveSpring(duration: 0.12)

        /// Soft bounce back after a swipe is released, continuing at the speed of the finger.
        static func swipeRelease(velocity: Double) -> Animation {
            .interpolatingSpring(duration: 0.4, bounce: 0.25, initialVelocity: velocity)
        }

        /// The animation to use, or `nil` when the user prefers reduced motion.
        static func resolved(_ animation: Animation, reduceMotion: Bool) -> Animation? {
            reduceMotion ? nil : animation
        }
    }
}

/// Red, green and blue components in the range 0...1.
private nonisolated struct RGB {
    let red: Double
    let green: Double
    let blue: Double

    init(_ red: Double, _ green: Double, _ blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

private nonisolated extension Color {
    /// A color that resolves to `light` or `dark` depending on the current interface style.
    /// Nonisolated because SwiftUI resolves colors off the main thread, e.g. while animating a fill.
    init(light: RGB, dark: RGB) {
        self.init(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: value.red, green: value.green, blue: value.blue, alpha: 1)
        })
    }
}
