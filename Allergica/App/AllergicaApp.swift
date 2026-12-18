import SwiftUI

@main
struct AllergicaApp: App {
    @State private var networkMonitor = NetworkMonitor()
    @State private var authService = AuthService()
    @State private var allergyStore = AllergyStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(networkMonitor)
                .environment(authService)
                .environment(allergyStore)
                .tint(Theme.Palette.accent)
        }
    }
}
