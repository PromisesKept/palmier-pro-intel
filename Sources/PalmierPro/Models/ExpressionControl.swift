import CoreGraphics
import Foundation

public enum ControlType: String, Codable, Sendable, CaseIterable {
    case slider
    case angle
    case checkbox
    case color
    case point
}

public struct ExpressionControl: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var type: ControlType
    public var numberValue: Double
    public var boolValue: Bool
    public var colorValue: TextStyle.RGBA
    public var pointValue: CGPoint

    public init(
        id: String = UUID().uuidString,
        name: String = "Control",
        type: ControlType = .slider,
        numberValue: Double = 0.0,
        boolValue: Bool = false,
        colorValue: TextStyle.RGBA = TextStyle.RGBA(),
        pointValue: CGPoint = .zero
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.numberValue = numberValue
        self.boolValue = boolValue
        self.colorValue = colorValue
        self.pointValue = pointValue
    }
}
