import CoreGraphics
import Foundation
import CoreImage

public enum ShapeRenderer {
    /// Renders a ShapeLayer into a CGPath
    public static func makePath(shape: ShapeLayer, in rect: CGRect) -> CGPath {
        let path = CGMutablePath()
        switch shape.kind {
        case .rectangle:
            if shape.cornerRadius > 0 {
                return CGPath(roundedRect: rect, cornerWidth: shape.cornerRadius, cornerHeight: shape.cornerRadius, transform: nil)
            } else {
                path.addRect(rect)
            }
        case .ellipse:
            path.addEllipse(in: rect)
        case .line:
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        case .polygon:
            let sides = max(3, shape.pointsCount)
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2.0
            for i in 0..<sides {
                let angle = (Double(i) * 2.0 * .pi / Double(sides)) - .pi / 2.0
                let pt = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            path.closeSubpath()
        case .star:
            let points = max(3, shape.pointsCount)
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let outerRadius = min(rect.width, rect.height) / 2.0
            let innerRadius = outerRadius * 0.4
            for i in 0..<(points * 2) {
                let r = i % 2 == 0 ? outerRadius : innerRadius
                let angle = (Double(i) * .pi / Double(points)) - .pi / 2.0
                let pt = CGPoint(x: center.x + r * cos(angle), y: center.y + r * sin(angle))
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            path.closeSubpath()
        case .bezier:
            if shape.bezierPoints.count >= 2 {
                let first = shape.bezierPoints[0].point
                path.move(to: CGPoint(x: rect.minX + first.x * rect.width, y: rect.minY + first.y * rect.height))
                for i in 0..<(shape.bezierPoints.count - 1) {
                    let p0 = shape.bezierPoints[i]
                    let p1 = shape.bezierPoints[i + 1]
                    let c1 = CGPoint(x: rect.minX + (p0.point.x + p0.outHandle.x) * rect.width, y: rect.minY + (p0.point.y + p0.outHandle.y) * rect.height)
                    let c2 = CGPoint(x: rect.minX + (p1.point.x + p1.inHandle.x) * rect.width, y: rect.minY + (p1.point.y + p1.inHandle.y) * rect.height)
                    let end = CGPoint(x: rect.minX + p1.point.x * rect.width, y: rect.minY + p1.point.y * rect.height)
                    path.addCurve(to: end, control1: c1, control2: c2)
                }
            }
        }
        return path
    }

    public static func makePath(shape: ShapeLayer, in rect: CGRect, frame: Int = 0, fps: Int = 30) -> CGPath {
        let base = makePath(shape: shape, in: rect)
        guard !shape.modifiers.isEmpty else { return base }
        return ShapeModifierEngine.apply(base, modifiers: shape.modifiers, frame: frame, fps: fps)
    }

    /// Trims path according to TrimPathSpec (start %, end %, offset %)
    public static func trimPath(_ rawPath: CGPath, spec: TrimPathSpec) -> CGPath {
        guard spec.start > 0.0 || spec.end < 1.0 else { return rawPath }
        // Copy path with stroked dash boundary approximation for trimmed path reveal
        let dashPhase = CGFloat(spec.offset)
        let lengths: [CGFloat] = [CGFloat(max(0.001, spec.end - spec.start)), 1.0]
        return rawPath.copy(dashingWithPhase: dashPhase, lengths: lengths)
    }
}
