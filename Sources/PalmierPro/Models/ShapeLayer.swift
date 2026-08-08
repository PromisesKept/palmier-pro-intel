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
    public var modifiers: [ShapeModifier]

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
        repeater: ShapeRepeater? = nil,
        modifiers: [ShapeModifier] = []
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
        self.modifiers = modifiers
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case pointsCount
        case cornerRadius
        case strokeWidth
        case strokeColor
        case dashPattern
        case fillType
        case fillColor
        case gradientColors
        case trimPath
        case bezierPoints
        case repeater
        case modifiers
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = (try? container.decode(ShapeKind.self, forKey: .kind)) ?? .rectangle
        self.pointsCount = (try? container.decode(Int.self, forKey: .pointsCount)) ?? 5
        self.cornerRadius = (try? container.decode(Double.self, forKey: .cornerRadius)) ?? 0
        self.strokeWidth = (try? container.decode(Double.self, forKey: .strokeWidth)) ?? 4
        self.strokeColor = (try? container.decode(TextStyle.RGBA.self, forKey: .strokeColor)) ?? TextStyle.RGBA(r: 1, g: 1, b: 1, a: 1)
        self.dashPattern = (try? container.decode([Double].self, forKey: .dashPattern)) ?? []
        self.fillType = (try? container.decode(FillType.self, forKey: .fillType)) ?? .solid
        self.fillColor = (try? container.decode(TextStyle.RGBA.self, forKey: .fillColor)) ?? TextStyle.RGBA(r: 0.2, g: 0.6, b: 1.0, a: 1)
        self.gradientColors = (try? container.decode([TextStyle.RGBA].self, forKey: .gradientColors)) ?? []
        self.trimPath = (try? container.decode(TrimPathSpec.self, forKey: .trimPath)) ?? TrimPathSpec()
        self.bezierPoints = (try? container.decode([BezierControlPoint].self, forKey: .bezierPoints)) ?? []
        self.repeater = try? container.decode(ShapeRepeater.self, forKey: .repeater)
        self.modifiers = (try? container.decode([ShapeModifier].self, forKey: .modifiers)) ?? []
    }
}

