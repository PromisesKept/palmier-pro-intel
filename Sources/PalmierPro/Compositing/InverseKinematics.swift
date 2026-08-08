import CoreGraphics
import Foundation

public struct IKSolution {
    public var angle1Degrees: Double
    public var angle2Degrees: Double
    public var isValid: Bool
}

public enum InverseKinematics {
    /// 2-Bone analytical IK solver for connected joint/limb chains
    public static func solve2Bone(
        length1 L1: Double,
        length2 L2: Double,
        target: CGPoint,
        flipKnee: Bool = false
    ) -> IKSolution {
        let x = Double(target.x)
        let y = Double(target.y)
        let distSq = x * x + y * y
        let dist = sqrt(distSq)

        // Reachability check
        guard dist > 0.001, dist <= (L1 + L2) else {
            let directAngle = atan2(y, x) * 180.0 / .pi
            return IKSolution(angle1Degrees: directAngle, angle2Degrees: 0.0, isValid: false)
        }

        // Law of Cosines for theta2
        let cosAngle2 = (distSq - L1 * L1 - L2 * L2) / (2.0 * L1 * L2)
        let clampedCos2 = max(-1.0, min(1.0, cosAngle2))
        var angle2 = acos(clampedCos2)
        if flipKnee { angle2 = -angle2 }

        // Angle theta1
        let k1 = L1 + L2 * cos(angle2)
        let k2 = L2 * sin(angle2)
        let angle1 = atan2(y, x) - atan2(k2, k1)

        return IKSolution(
            angle1Degrees: angle1 * 180.0 / .pi,
            angle2Degrees: angle2 * 180.0 / .pi,
            isValid: true
        )
    }
}
