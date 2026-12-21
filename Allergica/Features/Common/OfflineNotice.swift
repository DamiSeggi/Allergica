import SwiftUI

/// Pill above the bottom edge that tells that changes are disabled while there is no connection.
/// The content is inset by its height, but scrolls behind the free space around it.
private struct OfflineNotice: ViewModifier {
    @Environment(NetworkMonitor.self) private var network

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if !network.isOnline {
                Label("Offline. Changes are disabled.", systemImage: "wifi.slash")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.Palette.navy)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.Palette.selectedFill, in: Capsule())
                    .padding(.vertical, Theme.Spacing.sm)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
            }
        }
    }
}

extension View {
    /// Shows the offline pill below this view while there is no internet connection.
    func offlineNotice() -> some View {
        modifier(OfflineNotice())
    }
}
