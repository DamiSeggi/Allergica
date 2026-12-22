import SwiftUI

/// Explains what deleting the account removes and performs the deletion after confirmation.
struct DeleteAccountView: View {
    @Environment(AuthService.self) private var auth
    @Environment(AllergyStore.self) private var allergies
    @Environment(HistoryStore.self) private var history
    @Environment(FavoritesStore.self) private var favorites
    @AppStorage(StorageKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var isConfirming = false
    @State private var isDeleting = false
    @State private var errorMessage: LocalizedStringResource?

    private let sections = [
        LegalSection(
            heading: String(localized: "What will be deleted"),
            body: String(localized: """
            Your selected allergies, your favorites, your complete scan history and your guest account \
            are permanently removed from our servers.
            """)
        ),
        LegalSection(
            heading: String(localized: "This can't be undone"),
            body: String(localized: """
            Deleted data can't be restored. Afterwards, Allergica starts again with a new \
            guest session and the setup.
            """)
        )
    ]

    var body: some View {
        DocumentSectionsView(sections: sections)
            .safeAreaInset(edge: .bottom) {
                Button("Delete account and data") { isConfirming = true }
                    .buttonStyle(DestructiveButtonStyle())
                    .disabled(isDeleting)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Theme.Palette.background)
            }
            .navigationTitle("Delete account and data")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(isDeleting)
            .interactiveDismissDisabled(isDeleting)
            .overlay { if isDeleting { LoadingOverlay(title: "Deleting…") } }
            .confirmationDialog(
                "Delete your account and data?",
                isPresented: $isConfirming,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) {
                    Task { await deleteAccount() }
                }
            } message: {
                Text("Your allergies, favorites, scan history and guest account will be permanently deleted.")
            }
            .alert("Couldn't delete", isPresented: errorBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                if let errorMessage { Text(errorMessage) }
            }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    private func deleteAccount() async {
        isDeleting = true
        do {
            try await auth.deleteAccount()
        } catch {
            errorMessage = "Your account couldn't be deleted. Please check your connection and try again."
            isDeleting = false
            return
        }
        // The server data is gone; clear local state and start over as a new guest.
        allergies.reset()
        history.reset()
        favorites.reset()
        hasCompletedOnboarding = false
        await auth.startFreshSession()
        isDeleting = false
    }
}

#Preview {
    NavigationStack {
        DeleteAccountView()
    }
    .environment(AuthService())
    .environment(AllergyStore())
    .environment(HistoryStore())
    .environment(FavoritesStore())
}
