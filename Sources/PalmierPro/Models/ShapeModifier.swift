import CoreGraphics
import Foundation

public enum ShapeModifierType: String, Codable, Sendable, CaseIterable {
    case wigglePaths
    case roughenPaths
    case offsetPaths
    case twist
    case puckerBloat
    case zigZag
    case roundCorners
    case mergePaths
    case trimPaths
    case taper
}

public struct ShapeModifier: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var type: ShapeModifierType
    public var enabled: Bool
    public var params: [String: Double]
    
    public init(id: String = UUID().uuidString, type: ShapeModifierType, enabled: Bool = true, params: [String : Double] = [:]) {
        self.id = id
        self.type = type
        self.enabled = enabled
        self.params = params
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case type
        case enabled
        case params
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? container.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.type = try container.decode(ShapeModifierType.self, forKey: .type)
        self.enabled = (try? container.decode(Bool.self, forKey: .enabled)) ?? true
        self.params = (try? container.decode([String: Double].self, forKey: .params)) ?? [:]
    }
}

extension ShapeModifier {
    public static func wigglePaths(frequency: Double = 4, amplitude: Double = 10, detail: Double = 1) -> ShapeModifier {
        ShapeModifier(type: .wigglePaths, params: ["frequency": frequency, "amplitude": amplitude, "detail": detail])
    }
    public static func roughenPaths(roughness: Double = 0.5, detail: Double = 2) -> ShapeModifier {
        ShapeModifier(type: .roughenPaths, params: ["roughness": roughness, "detail": detail])
    }
    public static func offsetPaths(amount: Double = 10) -> ShapeModifier {
        ShapeModifier(type: .offsetPaths, params: ["amount": amount])
    }
    public static func twist(angle: Double = 45) -> ShapeModifier {
        ShapeModifier(type: .twist, params: ["angle": angle])
    }
    public static func puckerBloat(amount: Double = 0) -> ShapeModifier {
        ShapeModifier(type: .puckerBloat, params: ["amount": amount])
    }
    public static func zigZag(size: Double = 10, ridges: Double = 5, smooth: Double = 0) -> ShapeModifier {
        ShapeModifier(type: .zigZag, params: ["size": size, "ridges": ridges, "smooth": smooth])
    }
    public static func roundCorners(radius: Double = 8) -> ShapeModifier {
        ShapeModifier(type: .roundCorners, params: ["radius": radius])
    }
    public static func mergePaths() -> ShapeModifier {
        ShapeModifier(type: .mergePaths)
    }
    public static func trimPaths(start: Double = 0, end: Double = 1, offset: Double = 0) -> ShapeModifier {
        ShapeModifier(type: .trimPaths, params: ["start": start, "end": end, "offset": offset])
    }
    public static func taper(startWidth: Double = 1, endWidth: Double = 0) -> ShapeModifier {
        ShapeModifier(type: .taper, params: ["startWidth": startWidth, "endWidth": endWidth])
    }
}
