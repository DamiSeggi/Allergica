import SwiftUI

/// Empty-state content for screens that have no data to show yet.
/// Without a symbol, the Allergica logo is shown.
struct PlaceholderView: View {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    var systemImage: String?

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
            } icon: {
                if let systemImage {
                    Image(systemName: systemImage)
                } else {
                    BrandMark(size: Theme.Size.emptyStateLogo)
                }
            }
            .foregroundStyle(Theme.Palette.navy)
        } description: {
            Text(message)
                .padding(.top, Theme.Spacing.sm)
        }
        .background(Theme.Palette.background)
    }
}

#Preview {
    PlaceholderView(title: "Title", message: "Message", systemImage: "leaf")
}

#Preview("Logo") {
    PlaceholderView(title: "Title", message: "Message")
}
