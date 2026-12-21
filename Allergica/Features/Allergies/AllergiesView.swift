import SwiftUI

/// Allergies tab: select allergens and open the settings.
struct AllergiesView: View {
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            AllergenSelectionList()
                .navigationTitle("Allergies")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Settings", systemImage: "gearshape") {
                            isShowingSettings = true
                        }
                    }
                }
                .sheet(isPresented: $isShowingSettings) {
                    SettingsView()
                }
        }
    }
}

#Preview {
    AllergiesView()
        .environment(AllergyStore())
        .environment(NetworkMonitor())
}
