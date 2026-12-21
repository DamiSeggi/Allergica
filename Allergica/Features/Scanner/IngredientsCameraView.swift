import OSLog
import SwiftUI
import VisionKit

/// Full-screen camera for photographing an ingredient list: live preview, a close button and a shutter button.
struct IngredientsCameraView: View {
    let onFinish: (UIImage) -> Void
    let onCancel: () -> Void

    @State private var camera = CameraHandle()
    @State private var isCapturing = false
    @State private var didFail = false

    var body: some View {
        ZStack {
            IngredientsScannerView(camera: camera)
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.sm) {
                topBar
                hint
                Spacer()
                shutterButton
            }
            .padding(Theme.Spacing.md)
        }
        .background(Color.black)
        .alert("Couldn't take the photo", isPresented: $didFail) {
            Button("OK", role: .cancel) {}
        }
    }

    // MARK: - Controls

    private var topBar: some View {
        HStack {
            Button(action: onCancel) {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(Theme.Palette.navy)
                    .frame(width: Theme.Size.minimumTapTarget, height: Theme.Size.minimumTapTarget)
                    .background(.regularMaterial, in: Circle())
            }
            .accessibilityLabel("Close")
            Spacer()
        }
    }

    private var hint: some View {
        Text("Hold the camera close to the ingredients, then tap the button.")
            .font(.subheadline)
            .foregroundStyle(Theme.Palette.navy)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }

    private var shutterButton: some View {
        Button {
            Task { await capture() }
        } label: {
            ZStack {
                Circle().strokeBorder(.white, lineWidth: Theme.Size.shutterRing)
                Circle().fill(.white).padding(Theme.Size.shutterRing + Theme.Spacing.xs)
            }
            .frame(width: Theme.Size.shutterButton, height: Theme.Size.shutterButton)
            .shadow(color: .black.opacity(0.35), radius: 3)
        }
        .disabled(isCapturing)
        .accessibilityLabel("Take photo")
    }

    private func capture() async {
        isCapturing = true
        defer { isCapturing = false }
        do {
            try await onFinish(camera.capturePhoto())
        } catch {
            didFail = true
        }
    }
}

/// Gives the view access to the camera it has put on screen.
@MainActor
final class CameraHandle {
    struct NoCameraError: Error {}

    fileprivate weak var scanner: DataScannerViewController?

    func capturePhoto() async throws -> UIImage {
        guard let scanner else { throw NoCameraError() }
        return try await scanner.capturePhoto()
    }
}

/// Live camera preview. The text scanner is only used for its camera; the photo is read afterwards.
private struct IngredientsScannerView: UIViewControllerRepresentable {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Allergica",
        category: "ingredients-camera"
    )

    let camera: CameraHandle

    func makeUIViewController(context _: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: false,
            isHighlightingEnabled: false
        )
        camera.scanner = controller
        return controller
    }

    func updateUIViewController(_ controller: DataScannerViewController, context _: Context) {
        guard !controller.isScanning else { return }
        do {
            try controller.startScanning()
        } catch {
            Self.logger.error("Starting the camera failed: \(error.localizedDescription)")
        }
    }

    static func dismantleUIViewController(_ controller: DataScannerViewController, coordinator _: ()) {
        controller.stopScanning()
    }
}
