import SwiftUI

/// Full-screen notice shown while there is no internet connection.
struct OfflineView: View {
    let onRetry: () -> Void

    var body: some View {
        ErrorStateView(
            title: "No internet connection",
            message: "Allergica needs an internet connection to check products. Please connect and try again.",
            systemImage: "wifi.slash",
            onRetry: onRetry
        )
    }
}

#Preview {
    OfflineView {}
}
