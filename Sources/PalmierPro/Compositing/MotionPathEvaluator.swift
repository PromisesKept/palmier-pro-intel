import CoreGraphics
import Foundation

public enum MotionPathEvaluator {
    public struct PathSample: Equatable, Sendable {
        public var position: CGPoint
        public var rotationDegrees: Double
    }

    /// Evaluates position and tangent rotation at progress t (0...1) along a MotionPath
    public static func evaluate(path: MotionPath, progress rawProgress: Double) -> PathSample {
        guard path.points.count >= 2 else {
            let p = path.points.first?.point ?? .zero
            return PathSample(position: p, rotationDegrees: 0)
        }

        let t = applyLoopMode(rawProgress, mode: path.loopMode)
        let segmentCount = path.points.count - 1
        let scaledT = t * Double(segmentCount)
        let segmentIndex = min(Int(floor(scaledT)), segmentCount - 1)
        let segmentProgress = scaledT - Double(segmentIndex)

        let p0 = path.points[segmentIndex]
        let p1 = path.points[segmentIndex + 1]

        let start = p0.point
        let control1 = CGPoint(x: p0.point.x + p0.outHandle.x, y: p0.point.y + p0.outHandle.y)
        let control2 = CGPoint(x: p1.point.x + p1.inHandle.x, y: p1.point.y + p1.inHandle.y)
        let end = p1.point

        let pos = cubicBezierPoint(t: segmentProgress, p0: start, c1: control1, c2: control2, p1: end)
        let tangent = cubicBezierTangent(t: segmentProgress, p0: start, c1: control1, c2: control2, p1: end)

        let rotationDegrees = path.autoOrient ? (atan2(tangent.y, tangent.x) * 180.0 / .pi) : 0.0
        return PathSample(position: pos, rotationDegrees: rotationDegrees)
    }

    private static func applyLoopMode(_ t: Double, mode: MotionPathLoopMode) -> Double {
        switch mode {
        case .once:
            return max(0.0, min(1.0, t))
        case .loop:
            let mod = t.truncatingRemainder(dividingBy: 1.0)
            return mod < 0 ? mod + 1.0 : mod
        case .pingPong:
            let cycle = t.truncatingRemainder(dividingBy: 2.0)
            let norm = cycle < 0 ? cycle + 2.0 : cycle
            return norm > 1.0 ? 2.0 - norm : norm
        }
    }

    private static func cubicBezierPoint(t: Double, p0: CGPoint, c1: CGPoint, c2: CGPoint, p1: CGPoint) -> CGPoint {
        let u = 1.0 - t
        let tt = t * t
        let uu = u * u
        let uuu = uu * u
        let ttt = tt * t

        let x = uuu * p0.x + 3 * uu * t * c1.x + 3 * u * tt * c2.x + ttt * p1.x
        let y = uuu * p0.y + 3 * uu * t * c1.y + 3 * u * tt * c2.y + ttt * p1.y
        return CGPoint(x: x, y: y)
    }

    private static func cubicBezierTangent(t: Double, p0: CGPoint, c1: CGPoint, c2: CGPoint, p1: CGPoint) -> CGPoint {
        let u = 1.0 - t
        let dx = 3 * u * u * (c1.x - p0.x) + 6 * u * t * (c2.x - c1.x) + 3 * t * t * (p1.x - c2.x)
        let dy = 3 * u * u * (c1.y - p0.y) + 6 * u * t * (c2.y - c1.y) + 3 * t * t * (p1.y - c2.y)
        return CGPoint(x: dx, y: dy)
    }

    /// Converts MotionPath into keyframes for clip position and rotation
    public static func bakeToKeyframes(
        path: MotionPath,
        clip: inout Clip,
        fps: Double = 30.0
    ) {
        let durationFrames = max(1, clip.durationFrames)
        var posKeyframes: [Keyframe<AnimPair>] = []
        var rotKeyframes: [Keyframe<Double>] = []

        for frame in 0...durationFrames {
            let progress = Double(frame) / Double(durationFrames)
            let sample = evaluate(path: path, progress: progress)

            posKeyframes.append(Keyframe(offsetFrame: frame, value: AnimPair(x: sample.position.x, y: sample.position.y)))
            if path.autoOrient {
                rotKeyframes.append(Keyframe(offsetFrame: frame, value: sample.rotationDegrees))
            }
        }

        clip.positionTrack = KeyframeTrack(keyframes: posKeyframes)
        if path.autoOrient {
            clip.rotationTrack = KeyframeTrack(keyframes: rotKeyframes)
        }
    }
}
