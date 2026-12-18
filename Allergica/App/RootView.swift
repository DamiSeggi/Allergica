import SwiftUI

/// Gate between the offline notice, session start and the main app UI.
struct RootView: View {
    @Environment(NetworkMonitor.self) private var network
    @Environment(AuthService.self) private var auth

    var body: some View {
        if network.isOnline {
            content
                .task { await auth.start() }
        } else {
            OfflineView(onRetry: network.retry)
        }
    }

    @ViewBuilder private var content: some View {
        switch auth.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .signedIn:
            MainTabView()
        case let .failed(message):
            ErrorStateView(title: "Couldn't start", message: message) {
                Task { await auth.start() }
            }
        }
    }
}

#Preview {
    RootView()
        .environment(NetworkMonitor())
        .environment(AuthService())
}
