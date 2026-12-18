import SwiftUI

/// Scan tab: live camera view, result sheet and the camera access states.
struct ScannerView: View {
    var body: some View {
        NavigationStack {
            PlaceholderView(
                title: "Scan a product",
                message: "Point the camera at a barcode to check it against your allergies.",
                systemImage: "barcode.viewfinder"
            )
            .navigationTitle("Scan")
        }
    }
}

#Preview {
    ScannerView()
}
