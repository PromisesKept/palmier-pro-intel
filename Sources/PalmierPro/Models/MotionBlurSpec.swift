import Foundation

public struct MotionBlurSpec: Codable, Sendable, Equatable {
    public var isEnabled: Bool
    public var shutterAngle: Double // 0...720 degrees (default 180)
    public var shutterPhase: Double // -180...180 degrees (default -90)
    public var samples: Int         // 2...64
    public var isAdaptive: Bool

    public init(
        isEnabled: Bool = true,
        shutterAngle: Double = 180.0,
        shutterPhase: Double = -90.0,
        samples: Int = 16,
        isAdaptive: Bool = true
    ) {
        self.isEnabled = isEnabled
        self.shutterAngle = shutterAngle
        self.shutterPhase = shutterPhase
        self.samples = samples
        self.isAdaptive = isAdaptive
    }
}
