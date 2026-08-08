import CoreGraphics
import Foundation

public enum ShapeKind: String, Codable, Sendable, CaseIterable {
    case rectangle
    case ellipse
    case polygon
    case star
    case line
    case bezier
}

public enum FillType: String, Codable, Sendable, CaseIterable {
    case solid
    case linearGradient
    case radialGradient
    case none
}

public struct TrimPathSpec: Codable, Sendable, Equatable {
    public var start: Double  // 0.0 ... 1.0
    public var end: Double    // 0.0 ... 1.0
    public var offset: Double // 0.0 ... 1.0

    public init(start: Double = 0.0, end: Double = 1.0, offset: Double = 0.0) {
        self.start = start
        self.end = end
        self.offset = offset
    }
}

public struct ShapeLayer: Codable, Sendable, Equatable {
    public var kind: ShapeKind
    public var pointsCount: Int
    public var cornerRadius: Double
    public var strokeWidth: Double
    public var strokeColor: TextStyle.RGBA
    public var dashPattern: [Double]
    public var fillType: FillType
    public var fillColor: TextStyle.RGBA
    public var gradientColors: [TextStyle.RGBA]
    public var trimPath: TrimPathSpec
    public var bezierPoints: [BezierControlPoint]
    public var repeater: ShapeRepeater?

    public init(
        kind: ShapeKind = .rectangle,
        pointsCount: Int = 5,
        cornerRadius: Double = 0,
        strokeWidth: Double = 4,
        strokeColor: TextStyle.RGBA = TextStyle.RGBA(r: 1, g: 1, b: 1, a: 1),
        dashPattern: [Double] = [],
        fillType: FillType = .solid,
        fillColor: TextStyle.RGBA = TextStyle.RGBA(r: 0.2, g: 0.6, b: 1.0, a: 1),
        gradientColors: [TextStyle.RGBA] = [],
        trimPath: TrimPathSpec = TrimPathSpec(),
        bezierPoints: [BezierControlPoint] = [],
        repeater: ShapeRepeater? = nil
    ) {
        self.kind = kind
        self.pointsCount = pointsCount
        self.cornerRadius = cornerRadius
        self.strokeWidth = strokeWidth
        self.strokeColor = strokeColor
        self.dashPattern = dashPattern
        self.fillType = fillType
        self.fillColor = fillColor
        self.gradientColors = gradientColors
        self.trimPath = trimPath
        self.bezierPoints = bezierPoints
        self.repeater = repeater
    }
}
