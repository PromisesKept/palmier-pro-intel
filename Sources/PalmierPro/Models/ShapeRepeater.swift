import CoreGraphics
import Foundation

public enum RepeaterMode: String, Codable, Sendable, CaseIterable {
    case linear
    case radial
    case grid
}

public struct ShapeRepeater: Codable, Sendable, Equatable {
    public var count: Int
    public var mode: RepeaterMode
    public var positionOffset: CGPoint
    public var angleStep: Double
    public var scaleStep: Double
    public var opacityStep: Double
    public var gridCols: Int
    public var gridRows: Int

    public init(
        count: Int = 3,
        mode: RepeaterMode = .linear,
        positionOffset: CGPoint = CGPoint(x: 20, y: 0),
        angleStep: Double = 30.0,
        scaleStep: Double = 0.9,
        opacityStep: Double = 0.8,
        gridCols: Int = 3,
        gridRows: Int = 3
    ) {
        self.count = count
        self.mode = mode
        self.positionOffset = positionOffset
        self.angleStep = angleStep
        self.scaleStep = scaleStep
        self.opacityStep = opacityStep
        self.gridCols = gridCols
        self.gridRows = gridRows
    }
}
