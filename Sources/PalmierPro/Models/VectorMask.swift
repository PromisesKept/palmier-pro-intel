import CoreGraphics
import Foundation

public enum MaskBlendMode: String, Codable, Sendable, CaseIterable {
    case add
    case subtract
    case intersect
}

public struct VectorMask: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var isEnabled: Bool
    public var blendMode: MaskBlendMode
    public var feather: Double
    public var expansion: Double
    public var isInverted: Bool
    public var points: [BezierControlPoint]

    public init(
        id: String = UUID().uuidString,
        isEnabled: Bool = true,
        blendMode: MaskBlendMode = .add,
        feather: Double = 0.0,
        expansion: Double = 0.0,
        isInverted: Bool = false,
        points: [BezierControlPoint] = []
    ) {
        self.id = id
        self.isEnabled = isEnabled
        self.blendMode = blendMode
        self.feather = feather
        self.expansion = expansion
        self.isInverted = isInverted
        self.points = points
    }
}
