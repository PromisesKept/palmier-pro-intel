import CoreGraphics
import Foundation

public struct BezierControlPoint: Codable, Sendable, Equatable {
    public var point: CGPoint
    public var inHandle: CGPoint
    public var outHandle: CGPoint

    public init(
        point: CGPoint,
        inHandle: CGPoint = .zero,
        outHandle: CGPoint = .zero
    ) {
        self.point = point
        self.inHandle = inHandle
        self.outHandle = outHandle
    }
}

public enum MotionPathLoopMode: String, Codable, Sendable, CaseIterable {
    case once
    case loop
    case pingPong
}

public struct MotionPath: Codable, Sendable, Equatable {
    public var points: [BezierControlPoint]
    public var autoOrient: Bool
    public var loopMode: MotionPathLoopMode

    public init(
        points: [BezierControlPoint] = [],
        autoOrient: Bool = true,
        loopMode: MotionPathLoopMode = .once
    ) {
        self.points = points
        self.autoOrient = autoOrient
        self.loopMode = loopMode
    }
}
