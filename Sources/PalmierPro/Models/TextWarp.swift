import Foundation

public enum TextWarpStyle: String, Codable, Sendable, CaseIterable {
    case none
    case arc
    case arcLower
    case arcUpper
    case bulge
    case shellLower
    case shellUpper
    case flag
    case wave
    case fish
    case rise
    case fisheye
    case inflate
    case squeeze
    case twist
}

public struct TextWarpSpec: Codable, Sendable, Equatable {
    public var style: TextWarpStyle = .none
    public var bend: Double = 0        // -100...+100, default 0 (warp amount)
    public var horizontalDistort: Double = 0  // -100...+100
    public var verticalDistort: Double = 0    // -100...+100

    public init(style: TextWarpStyle = .none, bend: Double = 0, horizontalDistort: Double = 0, verticalDistort: Double = 0) {
        self.style = style
        self.bend = bend
        self.horizontalDistort = horizontalDistort
        self.verticalDistort = verticalDistort
    }

    private enum CodingKeys: String, CodingKey {
        case style, bend, horizontalDistort, verticalDistort
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            style: (try? c.decode(TextWarpStyle.self, forKey: .style)) ?? .none,
            bend: (try? c.decode(Double.self, forKey: .bend)) ?? 0.0,
            horizontalDistort: (try? c.decode(Double.self, forKey: .horizontalDistort)) ?? 0.0,
            verticalDistort: (try? c.decode(Double.self, forKey: .verticalDistort)) ?? 0.0
        )
    }
}
