import AVFoundation
import SwiftUI
import VisionKit

/// Scan tab: live camera view, result sheet and the camera access states.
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
        .sheet(item: resultBinding) { outcome in
            ScanResultView(
                outcome: outcome,
                onRetry: { model.retry(selectedKeys: allergies.selectedKeys) },
                onDone: { model.finishResult() }
            )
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
            PlaceholderView(
                title: "Scanning isn't available",
                message: "This device can't scan barcodes with the camera.",
                systemImage: "camera.metering.unknown"
            )
        }
    }

    private var scanner: some View {
        VStack(spacing: Theme.Spacing.md) {
            ZStack {
                BarcodeScannerView(isScanning: isScanning, onScan: handleScan)
                ScanFrameOverlay()
                if case .loading = model.phase {
                    LoadingOverlay(title: "Checking product…")
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.camera))
            .sensoryFeedback(.impact, trigger: model.phase)

            Text("Align the barcode within the frame.")
                .font(.subheadline)
                .foregroundStyle(Theme.Palette.secondaryText)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Palette.background)
    }

    private var deniedView: some View {
        VStack(spacing: Theme.Spacing.lg) {
            PlaceholderView(
                title: "Camera access needed",
                message: "Allow camera access in Settings to scan product barcodes.",
                systemImage: "camera.fill"
            )
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, Theme.Spacing.xl)
        }
        .background(Theme.Palette.background)
    }

    // MARK: - State

    private var isScanning: Bool {
        isVisible && model.phase == .scanning
    }

    private var resultBinding: Binding<ScanOutcome?> {
        Binding(
            get: { model.outcome },
            set: { newValue in
                if newValue == nil { model.finishResult() }
            }
        )
    }

    private func handleScan(_ barcode: String) {
        model.scan(barcode, selectedKeys: allergies.selectedKeys)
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
