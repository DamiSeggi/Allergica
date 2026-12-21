import SwiftUI

/// Bottom navigation: History (left), Scanner (center), Allergies (right).
struct MainTabView: View {
    enum Tab: Hashable {
        case history
        case scan
        case allergies
    }

    @Environment(FavoritesStore.self) private var favorites
    @Environment(NetworkMonitor.self) private var network
    @State private var selection: Tab = .scan

    var body: some View {
        TabView(selection: $selection) {
            HistoryView(onScanAnother: { selection = .scan })
                .offlineNotice()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                .tag(Tab.history)

            scanTab
                .offlineNotice()
                .tabItem { Label("Scan", image: .scanTabIcon) }
                .tag(Tab.scan)

            AllergiesView()
                .offlineNotice()
                .tabItem { Label("Allergies", systemImage: "leaf") }
                .tag(Tab.allergies)
        }
        .task { await favorites.load() }
    }

    @ViewBuilder private var scanTab: some View {
        if network.isOnline {
            ScannerView()
        } else {
            OfflineScanView()
        }
    }
}

#Preview {
    MainTabView()
        .environment(NetworkMonitor())
}
