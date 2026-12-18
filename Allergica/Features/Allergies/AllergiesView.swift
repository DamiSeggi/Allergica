import SwiftUI

struct AllergiesView: View {
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            PlaceholderView(
                title: "No allergies yet",
                message: "Add your allergies so Allergica can check products for you.",
                systemImage: "leaf"
            )
            .navigationTitle("Allergies")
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
}
