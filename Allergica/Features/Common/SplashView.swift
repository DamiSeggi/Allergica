import SwiftUI

/// Full-screen logo shown while the app starts up.
struct SplashView: View {
    var body: some View {
        BrandMark(size: Theme.Size.splashLogo)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.Palette.background)
    }
}

#Preview {
    SplashView()
}
