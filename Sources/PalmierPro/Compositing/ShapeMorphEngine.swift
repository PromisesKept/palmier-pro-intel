import CoreGraphics
import Foundation

public enum ShapeMorphEngine {
    /// Interpolates between two sets of BezierControlPoints for smooth Shape-to-Shape morphing
    public static func interpolatePoints(
        from startPoints: [BezierControlPoint],
        to endPoints: [BezierControlPoint],
        t progress: Double
    ) -> [BezierControlPoint] {
        let count = max(startPoints.count, endPoints.count)
        guard count > 0 else { return [] }

        var result: [BezierControlPoint] = []
        let t = max(0.0, min(1.0, progress))

        for i in 0..<count {
            let p0 = startPoints[min(i, startPoints.count - 1)]
            let p1 = endPoints[min(i, endPoints.count - 1)]

            let x = p0.point.x + (p1.point.x - p0.point.x) * t
            let y = p0.point.y + (p1.point.y - p0.point.y) * t

            let inX = p0.inHandle.x + (p1.inHandle.x - p0.inHandle.x) * t
            let inY = p0.inHandle.y + (p1.inHandle.y - p0.inHandle.y) * t

            let outX = p0.outHandle.x + (p1.outHandle.x - p0.outHandle.x) * t
            let outY = p0.outHandle.y + (p1.outHandle.y - p0.outHandle.y) * t

            result.append(BezierControlPoint(
                point: CGPoint(x: x, y: y),
                inHandle: CGPoint(x: inX, y: inY),
                outHandle: CGPoint(x: outX, y: outY)
            ))
        }

        return result
    }

    /// Evaluates stroke draw-on animation progress (Trim Path 0...1)
    public static func drawOnProgress(timeProgress: Double) -> TrimPathSpec {
        let t = max(0.0, min(1.0, timeProgress))
        return TrimPathSpec(start: 0.0, end: t, offset: 0.0)
    }

    /// Generates repeater path transform instances (Linear, Radial, Grid)
    public static func applyRepeater(
        basePath: CGPath,
        repeater: ShapeRepeater,
        in bounds: CGRect
    ) -> [CGAffineTransform] {
        var transforms: [CGAffineTransform] = []

        switch repeater.mode {
        case .linear:
            for i in 0..<max(1, repeater.count) {
                let dx = CGFloat(i) * repeater.positionOffset.x
                let dy = CGFloat(i) * repeater.positionOffset.y
                let scale = pow(repeater.scaleStep, Double(i))
                let transform = CGAffineTransform(translationX: dx, y: dy).scaledBy(x: scale, y: scale)
                transforms.append(transform)
            }
        case .radial:
            let count = max(1, repeater.count)
            let center = CGPoint(x: bounds.midX, y: bounds.midY)
            for i in 0..<count {
                let angle = (Double(i) * repeater.angleStep) * .pi / 180.0
                var transform = CGAffineTransform(translationX: center.x, y: center.y)
                transform = transform.rotated(by: angle)
                transform = transform.translatedBy(x: -center.x, y: -center.y)
                transforms.append(transform)
            }
        case .grid:
            let cols = max(1, repeater.gridCols)
            let rows = max(1, repeater.gridRows)
            let cellW = bounds.width / CGFloat(cols)
            let cellH = bounds.height / CGFloat(rows)
            for r in 0..<rows {
                for c in 0..<cols {
                    let dx = CGFloat(c) * cellW
                    let dy = CGFloat(r) * cellH
                    transforms.append(CGAffineTransform(translationX: dx, y: dy))
                }
            }
        }

        return transforms
    }
}
