import SwiftUI

/// Full-screen notice shown while there is no internet connection.
struct OfflineView: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 56))
                .foregroundStyle(Theme.Palette.accent)

            VStack(spacing: Theme.Spacing.sm) {
                Text("No internet connection")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.Palette.navy)
                Text("Allergica needs an internet connection to check products. Please connect and try again.")
                    .font(.body)
                    .foregroundStyle(Theme.Palette.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Button("Try again", action: onRetry)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Palette.background)
    }
}

#Preview {
    OfflineView {}
}
