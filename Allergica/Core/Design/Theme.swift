import SwiftUI

/// Design tokens for the Allergica look: white surfaces with blue / navy accents.
enum Theme {
    enum Palette {
        static let accent = Color(red: 0.145, green: 0.388, blue: 0.922) // blue
        static let navy = Color(red: 0.043, green: 0.122, blue: 0.267) // dark blue
        static let background = Color.white
        static let surface = Color(red: 0.961, green: 0.969, blue: 0.984)
        static let separator = Color(red: 0.89, green: 0.91, blue: 0.94)
        static let secondaryText = Color(red: 0.36, green: 0.42, blue: 0.52)

        static let statusOK = Color(red: 0.13, green: 0.65, blue: 0.36)
        static let statusUncertain = Color(red: 0.96, green: 0.65, blue: 0.14)
        static let statusNotOK = Color(red: 0.86, green: 0.21, blue: 0.27)
    }

    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let compact: CGFloat = 6
        static let sm: CGFloat = 8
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

    enum Size {
        static let heroIcon: CGFloat = 56
        static let thumbnailSmall: CGFloat = 52
        static let thumbnailLarge: CGFloat = 72
        static let thumbnailHero: CGFloat = 88
        static let statusIcon: CGFloat = 34
    }

    enum Motion {
        static let standard = Animation.easeInOut(duration: 0.3)
        static let disclosure = Animation.easeInOut(duration: 0.35)
        static let scroll = Animation.easeInOut(duration: 0.4)
    }
}
