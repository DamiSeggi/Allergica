import SwiftUI

/// Corner brackets in the center of the camera view that mark where to hold the barcode.
struct ScanFrameOverlay: View {
    private let widthRatio: CGFloat = 0.8
    private let aspectRatio: CGFloat = 0.55

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width * widthRatio
            ScanFrame()
                .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                .shadow(color: .black.opacity(0.35), radius: 3)
                .frame(width: width, height: width * aspectRatio)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Four rounded corner marks of a rectangle.
nonisolated struct ScanFrame: Shape {
    var cornerRadius: CGFloat = 20
    var cornerLength: CGFloat = 36

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = cornerRadius
        let length = cornerLength

        // Top left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + length))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.minY),
            tangent2End: CGPoint(x: rect.minX + length, y: rect.minY),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.minX + length, y: rect.minY))

        // Top right
        path.move(to: CGPoint(x: rect.maxX - length, y: rect.minY))
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: rect.minY),
            tangent2End: CGPoint(x: rect.maxX, y: rect.minY + length),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + length))

        // Bottom right
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - length))
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: rect.maxY),
            tangent2End: CGPoint(x: rect.maxX - length, y: rect.maxY),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.maxX - length, y: rect.maxY))

        // Bottom left
        path.move(to: CGPoint(x: rect.minX + length, y: rect.maxY))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.maxY),
            tangent2End: CGPoint(x: rect.minX, y: rect.maxY - length),
            radius: radius
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - length))

        return path
    }
}

#Preview {
    ScanFrameOverlay()
        .frame(height: 400)
        .background(.gray)
}
