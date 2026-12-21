import SwiftUI

private struct FavoritesErrorAlert: ViewModifier {
    let isActive: Bool

    @Environment(FavoritesStore.self) private var favorites

    func body(content: Content) -> some View {
        content.alert("Couldn't save", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = favorites.saveErrorMessage { Text(message) }
        }
    }

    private var isPresented: Binding<Bool> {
        Binding(
            get: { isActive && favorites.saveErrorMessage != nil },
            set: { if !$0 { favorites.saveErrorMessage = nil } }
        )
    }
}

extension View {
    /// Shows the error of a failed favorite change. Only the screen on top should be active, so the alert appears once.
    func favoritesErrorAlert(isActive: Bool = true) -> some View {
        modifier(FavoritesErrorAlert(isActive: isActive))
    }
}
