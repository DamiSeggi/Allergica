import SwiftUI

@main
struct AllergicaApp: App {
    @State private var networkMonitor = NetworkMonitor()
    @State private var authService = AuthService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(networkMonitor)
                .environment(authService)
                .tint(Theme.Palette.accent)
        }
    }
}
