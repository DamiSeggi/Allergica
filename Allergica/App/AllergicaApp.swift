import SwiftUI

/// App entry point: creates the shared services and the root view.
@main
struct AllergicaApp: App {
    @State private var networkMonitor = NetworkMonitor()
    @State private var authService = AuthService()
    @State private var allergyStore = AllergyStore()
    @State private var historyStore = HistoryStore()
    @State private var favoritesStore = FavoritesStore()
    @AppStorage(StorageKey.appearanceMode) private var appearance: AppearanceMode = .system

    init() {
        Theme.configureBarAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(networkMonitor)
                .environment(authService)
                .environment(allergyStore)
                .environment(historyStore)
                .environment(favoritesStore)
                .tint(Theme.Palette.accent)
                .onChange(of: appearance, initial: true) { _, mode in mode.apply() }
        }
    }
}
