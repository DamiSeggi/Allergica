import SwiftUI

/// Full-screen progress indicator for screens that are still loading.
struct LoadingView: View {
    var body: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.Palette.background)
    }
}

/// Floating progress card shown above content while an action is running.
struct LoadingOverlay: View {
    let title: LocalizedStringResource

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ProgressView()
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Theme.Palette.navy)
        }
        .padding(Theme.Spacing.lg)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    LoadingOverlay(title: "Checking product…")
}
