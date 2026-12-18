import SwiftUI

/// Gate between the offline notice and the main app UI.
struct RootView: View {
    @Environment(NetworkMonitor.self) private var network

    var body: some View {
        if network.isOnline {
            MainTabView()
        } else {
            OfflineView(onRetry: network.retry)
        }
    }
}

#Preview {
    RootView()
        .environment(NetworkMonitor())
}
