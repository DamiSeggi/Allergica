import SwiftUI

/// Full-screen error notice with a retry action.
struct ErrorStateView: View {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    var systemImage = "exclamationmark.triangle"
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.Size.heroIcon))
                .foregroundStyle(Theme.Palette.accent)

            VStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.Palette.navy)
                Text(message)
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
    ErrorStateView(title: "Something went wrong", message: "Please try again.") {}
}
