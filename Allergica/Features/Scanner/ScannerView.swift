import AVFoundation
import SwiftUI
import VisionKit

/// Scan tab: live camera view, manual barcode entry, result sheet and the camera access states.
struct ScannerView: View {
    private enum CameraAccess {
        case undetermined
        case authorized
        case denied
        case unsupported
    }

    @Environment(AllergyStore.self) private var allergies
    @Environment(HistoryStore.self) private var history
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var model = ScannerViewModel()
    @State private var cameraAccess: CameraAccess = .undetermined
    @State private var isVisible = false
    @State private var isEnteringBarcode = false
    @State private var isPhotographing = false
    /// Set by the result's photo button; the camera opens once the result has closed, so the two don't overlap.
    @State private var isPhotoRequested = false
    /// Typed barcode that is looked up once the entry sheet has closed, so the two sheets don't overlap.
    @State private var submittedBarcode: String?

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Scan")
                .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { isVisible = true }
        .onDisappear {
            isVisible = false
            model.cancel()
        }
        .task { await refreshCameraAccess() }
        .onChange(of: model.outcome) { _, outcome in
            if let outcome {
                Task { await history.add(outcome) }
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active, cameraAccess == .denied {
                Task { await refreshCameraAccess() }
            }
        }
        .sheet(isPresented: $isEnteringBarcode, onDismiss: checkSubmittedBarcode) {
            ManualBarcodeSheet { barcode in
                submittedBarcode = barcode
                isEnteringBarcode = false
            }
        }
        .sheet(item: resultBinding, onDismiss: openRequestedCamera) { outcome in
            ScanResultView(
                outcome: outcome,
                onRetry: { model.retry(selectedKeys: allergies.selectedKeys) },
                onDone: { model.finishResult() },
                onPhotograph: {
                    isPhotoRequested = true
                    model.finishResult()
                }
            )
        }
        .fullScreenCover(isPresented: $isPhotographing) {
            IngredientsCameraView(
                onFinish: { image in
                    isPhotographing = false
                    model.readIngredients(from: image, selectedKeys: allergies.selectedKeys)
                },
                onCancel: { isPhotographing = false }
            )
        }
        .alert("Couldn't read the text", isPresented: $model.didFailToReadPhoto) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("No text found. Hold the camera close to the ingredients in good light and try again.")
        }
    }

    // MARK: - Content

    @ViewBuilder private var content: some View {
        switch cameraAccess {
        case .undetermined:
            LoadingView()
        case .authorized:
            scanner
        case .denied:
            deniedView
        case .unsupported:
            unsupportedView
        }
    }

    private var scanner: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ZStack {
                BarcodeScannerView(isScanning: isScanning, onScan: lookUp)
                ScanFrameOverlay()
                loadingOverlay
            }
            .overlay(alignment: .top) { scanHint }
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.camera))
            .sensoryFeedback(.impact, trigger: model.phase)

            manualEntryLink(isCameraAvailable: true)
        }
        .padding([.horizontal, .top], Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.Palette.background)
    }

    private var scanHint: some View {
        Text("Align the barcode within the frame.")
            .font(.subheadline)
            .foregroundStyle(Theme.Palette.navy)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(.regularMaterial, in: Capsule())
            .padding(Theme.Spacing.md)
    }

    private var deniedView: some View {
        viewWithoutCamera(PlaceholderView(
            title: "Camera access needed",
            message: "Allow camera access in Settings to scan product barcodes.",
            systemImage: "camera.fill"
        )) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private var unsupportedView: some View {
        viewWithoutCamera(PlaceholderView(
            title: "Scanning isn't available",
            message: "This device can't scan barcodes with the camera.",
            systemImage: "camera.metering.unknown"
        )) {}
    }

    /// Layout of the states without a camera: explanation, own actions and manual entry.
    private func viewWithoutCamera(
        _ placeholder: PlaceholderView,
        @ViewBuilder actions: () -> some View
    ) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            placeholder
            actions()
            manualEntryLink(isCameraAvailable: false)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.Palette.background)
        .overlay { loadingOverlay }
    }

    private func manualEntryLink(isCameraAvailable: Bool) -> some View {
        ManualEntryLink(isCameraAvailable: isCameraAvailable) { isEnteringBarcode = true }
            .disabled(model.phase != .scanning)
    }

    @ViewBuilder private var loadingOverlay: some View {
        switch model.phase {
        case .loading:
            LoadingOverlay(title: "Checking product…")
        case .readingPhoto:
            LoadingOverlay(title: "Reading text…")
        case .scanning, .result:
            EmptyView()
        }
    }

    // MARK: - State

    private var isScanning: Bool {
        isVisible && model.phase == .scanning
            && !isEnteringBarcode && submittedBarcode == nil && !isPhotographing && !isPhotoRequested
    }

    private var resultBinding: Binding<ScanOutcome?> {
        Binding(
            get: { model.outcome },
            set: { newValue in
                if newValue == nil { model.finishResult() }
            }
        )
    }

    private func lookUp(_ barcode: String) {
        model.lookUp(barcode, selectedKeys: allergies.selectedKeys)
    }

    private func openRequestedCamera() {
        guard isPhotoRequested else { return }
        isPhotoRequested = false
        isPhotographing = true
    }

    private func checkSubmittedBarcode() {
        guard let barcode = submittedBarcode else { return }
        submittedBarcode = nil
        lookUp(barcode)
    }

    private func refreshCameraAccess() async {
        guard DataScannerViewController.isSupported else {
            cameraAccess = .unsupported
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraAccess = .authorized
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            cameraAccess = granted ? .authorized : .denied
        case .denied, .restricted:
            cameraAccess = .denied
        @unknown default:
            cameraAccess = .denied
        }
    }
}

#Preview {
    ScannerView()
        .environment(AllergyStore())
        .environment(HistoryStore())
}
