import SwiftUI

@main
struct AllergicaApp: App {
    @State private var networkMonitor = NetworkMonitor()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(networkMonitor)
                .tint(Theme.Palette.accent)
        }
    }
}
