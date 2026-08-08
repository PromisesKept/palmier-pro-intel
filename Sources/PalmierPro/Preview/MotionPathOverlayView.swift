import SwiftUI

struct MotionPathOverlayView: View {
    @Environment(EditorViewModel.self) var editor
    var motionPath: MotionPath

    private let handleSize: CGFloat = AppTheme.Spacing.smMd
    private let pathColor = AppTheme.Accent.primary
    private let handleColor = AppTheme.MediaOverlay.primaryColor

    var body: some View {
        GeometryReader { geo in
            let points = motionPath.points
            if points.count >= 2 {
                Path { path in
                    let first = points[0].point
                    path.move(to: convertPoint(first, in: geo.size))

                    for i in 0..<(points.count - 1) {
                        let p0 = points[i]
                        let p1 = points[i + 1]
                        let c1 = convertPoint(CGPoint(x: p0.point.x + p0.outHandle.x, y: p0.point.y + p0.outHandle.y), in: geo.size)
                        let c2 = convertPoint(CGPoint(x: p1.point.x + p1.inHandle.x, y: p1.point.y + p1.inHandle.y), in: geo.size)
                        let end = convertPoint(p1.point, in: geo.size)
                        path.addCurve(to: end, control1: c1, control2: c2)
                    }
                }
                .stroke(pathColor, style: StrokeStyle(lineWidth: AppTheme.BorderWidth.medium, dash: [4, 4]))

                ForEach(0..<points.count, id: \.self) { idx in
                    let pt = convertPoint(points[idx].point, in: geo.size)
                    Circle()
                        .fill(handleColor)
                        .frame(width: handleSize, height: handleSize)
                        .position(pt)

                    if points[idx].outHandle != .zero {
                        let c1 = convertPoint(CGPoint(x: points[idx].point.x + points[idx].outHandle.x, y: points[idx].point.y + points[idx].outHandle.y), in: geo.size)
                        Path { p in
                            p.move(to: pt)
                            p.addLine(to: c1)
                        }
                        .stroke(handleColor.opacity(0.6), lineWidth: 1)

                        Circle()
                            .stroke(handleColor, lineWidth: 1.5)
                            .background(Circle().fill(Color.white))
                            .frame(width: handleSize * 0.8, height: handleSize * 0.8)
                            .position(c1)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func convertPoint(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: point.x * size.width, y: point.y * size.height)
    }
}
