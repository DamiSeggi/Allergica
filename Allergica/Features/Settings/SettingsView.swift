import SwiftUI

/// Settings sheet: preferences, legal documents, app information and account deletion.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PlaceholderView(
                title: "Settings",
                message: "Session, legal information and account deletion will be available here.",
                systemImage: "gearshape"
            )
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
