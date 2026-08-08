import Foundation

public enum RotoMode: String, Codable, Sendable, CaseIterable {
    case personSegmentation
    case foregroundObject
    case smartBezier
}

public struct RotoscopingSpec: Codable, Sendable, Equatable {
    public var isEnabled: Bool
    public var mode: RotoMode
    public var edgeSoftness: Double   // Edge refinement softness (px)
    public var erosionDilation: Double // Edge erosion / expansion (px)
    public var isInverted: Bool
    public var trackedMotionId: String? // Linked motion tracking ID

    public init(
        isEnabled: Bool = true,
        mode: RotoMode = .personSegmentation,
        edgeSoftness: Double = 2.0,
        erosionDilation: Double = 0.0,
        isInverted: Bool = false,
        trackedMotionId: String? = nil
    ) {
        self.isEnabled = isEnabled
        self.mode = mode
        self.edgeSoftness = edgeSoftness
        self.erosionDilation = erosionDilation
        self.isInverted = isInverted
        self.trackedMotionId = trackedMotionId
    }
}
