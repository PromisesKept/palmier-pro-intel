import CoreGraphics
import Foundation

public struct CharacterGlyphTransform {
    public var character: Character
    public var position: CGPoint
    public var rotationDegrees: Double
    public var scale: Double
    public var opacity: Double
}

public enum TextOnPathEngine {
    /// Positions characters along a MotionPath or Bezier control point path
    public static func layoutTextOnPath(
        text: String,
        pathPoints: [BezierControlPoint],
        letterSpacing: Double = 0.0,
        in bounds: CGRect
    ) -> [CharacterGlyphTransform] {
        guard !text.isEmpty, pathPoints.count >= 2 else { return [] }

        var transforms: [CharacterGlyphTransform] = []
        let charCount = text.count
        let characters = Array(text)
        let motionPath = MotionPath(isEnabled: true, autoOrient: true, loopMode: .once, points: pathPoints)

        for (i, char) in characters.enumerated() {
            let t = Double(i) / Double(max(1, charCount - 1))
            let sample = MotionPathEvaluator.evaluate(path: motionPath, progress: t)

            let pos = CGPoint(
                x: bounds.minX + sample.position.x * bounds.width + CGFloat(i) * CGFloat(letterSpacing),
                y: bounds.minY + sample.position.y * bounds.height
            )

            transforms.append(CharacterGlyphTransform(
                character: char,
                position: pos,
                rotationDegrees: sample.rotationDegrees,
                scale: 1.0,
                opacity: 1.0
            ))
        }

        return transforms
    }
}
