import Foundation
import Observation
import Supabase

/// Handles the guest session via Supabase Anonymous Auth.
@Observable
final class AuthService {
    enum State: Equatable {
        case loading
        case signedIn(userID: UUID)
        case failed(message: String)
    }

    private(set) var state: State = .loading

    private let auth = SupabaseProvider.client.auth

    /// Restores an existing session or starts a new anonymous one.
    func start() async {
        state = .loading
        do {
            if auth.currentSession != nil {
                // Validates and refreshes the stored session; never silently replaces the user.
                let session = try await auth.session
                state = .signedIn(userID: session.user.id)
            } else {
                let session = try await auth.signInAnonymously()
                state = .signedIn(userID: session.user.id)
            }
        } catch {
            state = .failed(message: "We couldn't start your session. Please check your connection and try again.")
        }
    }
}
