import SwiftUI

/// Temporary empty-state content for screens that are built in later milestones.
struct PlaceholderView: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
                .foregroundStyle(Theme.Palette.navy)
        } description: {
            Text(message)
        }
    }
}

#Preview {
    PlaceholderView(title: "Title", message: "Message", systemImage: "leaf")
}
