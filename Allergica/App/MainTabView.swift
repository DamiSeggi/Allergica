import SwiftUI

/// Bottom navigation: History (left), Scanner (center), Allergies (right).
struct MainTabView: View {
    enum Tab: Hashable {
        case history
        case scan
        case allergies
    }

    @Environment(FavoritesStore.self) private var favorites
    @State private var selection: Tab = .scan

    var body: some View {
        TabView(selection: $selection) {
            HistoryView(onScanAnother: { selection = .scan })
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                .tag(Tab.history)

            ScannerView()
                .tabItem { Label("Scan", image: .scanTabIcon) }
                .tag(Tab.scan)

            AllergiesView()
                .tabItem { Label("Allergies", systemImage: "leaf") }
                .tag(Tab.allergies)
        }
        .task { await favorites.load() }
    }
}

#Preview {
    MainTabView()
}
