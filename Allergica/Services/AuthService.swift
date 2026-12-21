import Foundation
import Observation
import Supabase

/// Handles the guest session via Supabase Anonymous Auth.
@Observable
final class AuthService {
    enum State: Equatable {
        case loading
        case signedIn(userID: UUID)
        case failed(message: LocalizedStringResource)
    }

    private(set) var state: State = .loading
    /// Incremented whenever a new anonymous session replaces the previous one.
    private(set) var sessionGeneration = 0

    private static let startFailedMessage: LocalizedStringResource =
        "We couldn't start your session. Please check your connection and try again."

    private let auth = SupabaseProvider.client.auth

    /// Restores an existing session or starts a new anonymous one.
    /// A stored session whose user no longer exists on the server is replaced by a new one.
    func start() async {
        state = .loading
        do {
            if auth.currentSession != nil {
                // Refreshes the stored session if needed, then confirms the user still exists.
                let session = try await auth.session
                _ = try await auth.user()
                state = .signedIn(userID: session.user.id)
            } else {
                let session = try await auth.signInAnonymously()
                state = .signedIn(userID: session.user.id)
            }
        } catch let error as AuthError where error.isInvalidSession {
            await startFreshSession()
        } catch {
            state = .failed(message: Self.startFailedMessage)
        }
    }

    /// Permanently deletes the signed-in user and, via cascade, all of their data on the server.
    func deleteAccount() async throws {
        try await SupabaseProvider.client.rpc("delete_own_account").execute()
    }

    /// Discards the stored session and starts a new anonymous one. Data saved for offline use belonged to the
    /// previous user and is removed.
    func startFreshSession() async {
        sessionGeneration += 1
        OfflineCache.shared.removeAll()
        state = .loading
        try? await auth.signOut(scope: .local)
        do {
            let session = try await auth.signInAnonymously()
            state = .signedIn(userID: session.user.id)
        } catch {
            state = .failed(message: Self.startFailedMessage)
        }
    }
}

private extension AuthError {
    /// True if the server rejected the stored session itself (e.g. the user was deleted),
    /// as opposed to a temporary problem such as no connection or a server error.
    var isInvalidSession: Bool {
        switch self {
        case .sessionMissing:
            true
        case let .api(_, errorCode, _, response):
            [ErrorCode.userNotFound, .sessionNotFound, .refreshTokenNotFound, .refreshTokenAlreadyUsed]
                .contains(errorCode)
                || [401, 403, 404].contains(response.statusCode)
        default:
            false
        }
    }
}
