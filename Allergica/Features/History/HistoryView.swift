import SwiftUI

struct HistoryView: View {
    var body: some View {
        NavigationStack {
            PlaceholderView(
                title: "No scans yet",
                message: "Products you scan will appear here.",
                systemImage: "clock.arrow.circlepath"
            )
            .navigationTitle("History")
        }
    }
}

#Preview {
    HistoryView()
}
