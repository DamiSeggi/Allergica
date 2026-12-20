import SwiftUI

/// Gate between the offline notice, session start, onboarding and the main app UI.
struct RootView: View {
    @Environment(NetworkMonitor.self) private var network
    @Environment(AuthService.self) private var auth
    @Environment(AllergyStore.self) private var allergies
    @AppStorage(StorageKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    /// Whether onboarding is shown. Resolved once, after the first successful allergy load.
    @State private var isOnboarding: Bool?

    var body: some View {
        if network.isOnline {
            sessionContent
                .task { await auth.start() }
                .onChange(of: auth.sessionGeneration) {
                    isOnboarding = nil
                }
        } else {
            OfflineView(onRetry: network.retry)
        }
    }

    @ViewBuilder private var sessionContent: some View {
        switch auth.state {
        case .loading:
            LoadingView()
        case .signedIn:
            allergyContent
                .task { await loadAllergies() }
        case let .failed(message):
            ErrorStateView(title: "Couldn't start", message: message) {
                Task { await auth.start() }
            }
        }
    }

    @ViewBuilder private var allergyContent: some View {
        switch allergies.loadState {
        case .idle, .loading:
            LoadingView()
        case .failed:
            ErrorStateView(
                title: "Couldn't load your allergies",
                message: "Please check your connection and try again."
            ) {
                Task { await loadAllergies() }
            }
        case .loaded:
            switch isOnboarding {
            case .none:
                LoadingView()
            case .some(true):
                OnboardingView {
                    hasCompletedOnboarding = true
                    isOnboarding = false
                }
            case .some(false):
                MainTabView()
            }
        }
    }

    private func loadAllergies() async {
        await allergies.load()
        // Users who already have saved allergies (e.g. after a reinstall) skip onboarding.
        if isOnboarding == nil, allergies.loadState == .loaded {
            isOnboarding = !hasCompletedOnboarding && allergies.selectedKeys.isEmpty
        }
    }
}

#Preview {
    RootView()
        .environment(NetworkMonitor())
        .environment(AuthService())
        .environment(AllergyStore())
}
