import CoreGraphics
import Foundation

public enum DeformerType: String, Codable, Sendable, CaseIterable {
    case puppetPin
    case meshWarp
    case bezierWarp
    case bend
    case twist
    case springJoint
}

public struct PuppetPin: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var originalPosition: CGPoint
    public var currentPosition: CGPoint
    public var stiffness: Double
    public var isFixed: Bool
    public var positionTrack: KeyframeTrack<AnimPair>?

    public init(id: String, originalPosition: CGPoint, currentPosition: CGPoint, stiffness: Double, isFixed: Bool, positionTrack: KeyframeTrack<AnimPair>? = nil) {
        self.id = id
        self.originalPosition = originalPosition
        self.currentPosition = currentPosition
        self.stiffness = stiffness
        self.isFixed = isFixed
        self.positionTrack = positionTrack
    }

    private enum CodingKeys: String, CodingKey {
        case id, originalPosition, currentPosition, stiffness, isFixed, positionTrack
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.originalPosition = (try? c.decode(CGPoint.self, forKey: .originalPosition)) ?? .zero
        self.currentPosition = (try? c.decode(CGPoint.self, forKey: .currentPosition)) ?? .zero
        self.stiffness = (try? c.decode(Double.self, forKey: .stiffness)) ?? 1.0
        self.isFixed = (try? c.decode(Bool.self, forKey: .isFixed)) ?? false
        self.positionTrack = try? c.decode(KeyframeTrack<AnimPair>.self, forKey: .positionTrack)
    }
}

public struct MeshWarpGrid: Codable, Sendable, Equatable {
    public var cols: Int
    public var rows: Int
    public var displacements: [CGPoint]

    public init(cols: Int = 4, rows: Int = 4, displacements: [CGPoint] = []) {
        self.cols = cols
        self.rows = rows
        self.displacements = displacements
    }

    private enum CodingKeys: String, CodingKey {
        case cols, rows, displacements
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.cols = (try? c.decode(Int.self, forKey: .cols)) ?? 4
        self.rows = (try? c.decode(Int.self, forKey: .rows)) ?? 4
        self.displacements = (try? c.decode([CGPoint].self, forKey: .displacements)) ?? []
    }
}

public struct DeformerSpec: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var type: DeformerType
    public var enabled: Bool
    public var puppetPins: [PuppetPin]
    public var meshGrid: MeshWarpGrid?
    public var bezierCorners: [CGPoint]
    public var amount: Double
    public var axis: CGPoint
    public var springPinAId: String?
    public var springPinBId: String?
    public var springRestLength: Double
    public var springStiffness: Double
    public var springDamping: Double

    public init(
        id: String = UUID().uuidString,
        type: DeformerType,
        enabled: Bool = true,
        puppetPins: [PuppetPin] = [],
        meshGrid: MeshWarpGrid? = nil,
        bezierCorners: [CGPoint] = [],
        amount: Double = 0.0,
        axis: CGPoint = CGPoint(x: 0.5, y: 0.5),
        springPinAId: String? = nil,
        springPinBId: String? = nil,
        springRestLength: Double = 0,
        springStiffness: Double = 0,
        springDamping: Double = 0
    ) {
        self.id = id
        self.type = type
        self.enabled = enabled
        self.puppetPins = puppetPins
        self.meshGrid = meshGrid
        self.bezierCorners = bezierCorners
        self.amount = amount
        self.axis = axis
        self.springPinAId = springPinAId
        self.springPinBId = springPinBId
        self.springRestLength = springRestLength
        self.springStiffness = springStiffness
        self.springDamping = springDamping
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, enabled, puppetPins, meshGrid, bezierCorners, amount, axis
        case springPinAId, springPinBId, springRestLength, springStiffness, springDamping
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.type = try c.decode(DeformerType.self, forKey: .type)
        self.enabled = (try? c.decode(Bool.self, forKey: .enabled)) ?? true
        self.puppetPins = (try? c.decode([PuppetPin].self, forKey: .puppetPins)) ?? []
        self.meshGrid = try? c.decode(MeshWarpGrid.self, forKey: .meshGrid)
        self.bezierCorners = (try? c.decode([CGPoint].self, forKey: .bezierCorners)) ?? []
        self.amount = (try? c.decode(Double.self, forKey: .amount)) ?? 0.0
        self.axis = (try? c.decode(CGPoint.self, forKey: .axis)) ?? CGPoint(x: 0.5, y: 0.5)
        self.springPinAId = try? c.decode(String.self, forKey: .springPinAId)
        self.springPinBId = try? c.decode(String.self, forKey: .springPinBId)
        self.springRestLength = (try? c.decode(Double.self, forKey: .springRestLength)) ?? 0
        self.springStiffness = (try? c.decode(Double.self, forKey: .springStiffness)) ?? 0
        self.springDamping = (try? c.decode(Double.self, forKey: .springDamping)) ?? 0
    }
}

extension DeformerSpec {
    public static func puppetPin(pins: [PuppetPin]) -> DeformerSpec {
        DeformerSpec(type: .puppetPin, puppetPins: pins)
    }
    public static func meshWarp(cols: Int = 4, rows: Int = 4) -> DeformerSpec {
        DeformerSpec(type: .meshWarp, meshGrid: MeshWarpGrid(cols: cols, rows: rows, displacements: Array(repeating: .zero, count: (cols + 1) * (rows + 1))))
    }
    public static func bezierWarp() -> DeformerSpec {
        let corners = [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 0)]
        return DeformerSpec(type: .bezierWarp, bezierCorners: corners)
    }
    public static func bend(amount: Double = 0) -> DeformerSpec {
        DeformerSpec(type: .bend, amount: amount)
    }
    public static func twist(amount: Double = 0) -> DeformerSpec {
        DeformerSpec(type: .twist, amount: amount)
    }
    public static func springJoint(pinAId: String, pinBId: String, restLength: Double = 0, stiffness: Double = 1.0, damping: Double = 0.5) -> DeformerSpec {
        DeformerSpec(type: .springJoint, springPinAId: pinAId, springPinBId: pinBId, springRestLength: restLength, springStiffness: stiffness, springDamping: damping)
    }
}
