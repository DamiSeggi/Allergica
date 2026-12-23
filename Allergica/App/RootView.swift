import SwiftUI

/// Gate between the offline notice, session start, onboarding and the main app UI.
/// The logo stays visible for a minimum time while the app starts.
struct RootView: View {
    @Environment(NetworkMonitor.self) private var network
    @Environment(AuthService.self) private var auth
    @Environment(AllergyStore.self) private var allergies
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(StorageKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    /// Whether onboarding is shown. Resolved once, after the first successful allergy load.
    @State private var isOnboarding: Bool?
    @State private var isSplashFinished = false

    private static let minimumSplashDuration: Duration = .seconds(1.5)

    var body: some View {
        content
            .overlay {
                if !isSplashFinished {
                    SplashView()
                        .transition(.opacity)
                }
            }
            .animation(
                Theme.Motion.resolved(Theme.Motion.standard, reduceMotion: reduceMotion),
                value: isSplashFinished
            )
            .task {
                try? await Task.sleep(for: Self.minimumSplashDuration)
                isSplashFinished = true
            }
    }

    @ViewBuilder private var content: some View {
        if network.isOnline {
            sessionContent
                .task { await auth.start() }
                .onChange(of: auth.sessionGeneration) {
                    // A new guest session has no allergies, so the setup is shown again.
                    hasCompletedOnboarding = false
                    isOnboarding = nil
                }
        } else if OfflineCache.shared.contains(AllergyStore.cacheName) {
            offlineContent
        } else {
            OfflineView(onRetry: network.retry)
        }
    }

    /// Without a connection, the app opens with the data saved on the device: the history can be viewed,
    /// everything that needs the server is switched off.
    @ViewBuilder private var offlineContent: some View {
        if allergies.loadState == .loaded {
            MainTabView()
        } else {
            SplashView()
                .task { allergies.loadFromCache() }
        }
    }

    @ViewBuilder private var sessionContent: some View {
        switch auth.state {
        case .loading:
            SplashView()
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
            SplashView()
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
                SplashView()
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
