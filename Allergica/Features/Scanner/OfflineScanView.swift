import SwiftUI

/// Takes the place of the scanner while there is no connection, since products are looked up online.
struct OfflineScanView: View {
    var body: some View {
        PlaceholderView(
            title: "Scanning needs the internet",
            message: "Connect to the internet to scan products. Your history is still available.",
            systemImage: "wifi.slash"
        )
    }
}

#Preview {
    OfflineScanView()
}
