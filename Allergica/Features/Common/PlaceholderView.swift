import SwiftUI

/// Empty-state content for screens that have no data to show yet.
struct PlaceholderView: View {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    let systemImage: String

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
            } icon: {
                Image(systemName: systemImage)
            }
            .foregroundStyle(Theme.Palette.navy)
        } description: {
            Text(message)
        }
    }
}

#Preview {
    PlaceholderView(title: "Title", message: "Message", systemImage: "leaf")
}
