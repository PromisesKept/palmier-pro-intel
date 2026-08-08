import CoreGraphics
import Foundation

public enum ParticlePreset: String, Codable, Sendable, CaseIterable {
    case dust
    case smoke
    case sparks
    case confetti
    case snow
    case rain
    case fireflies
}

public struct ParticleSpec: Codable, Sendable, Equatable {
    public var isEnabled: Bool
    public var preset: ParticlePreset
    public var birthRate: Double
    public var lifetime: Double
    public var velocity: Double
    public var gravity: CGPoint
    public var wind: CGPoint
    public var turbulence: Double
    public var attraction: Double
    public var sizeStart: Double
    public var sizeEnd: Double
    public var opacityStart: Double
    public var opacityEnd: Double
    public var colorStart: TextStyle.RGBA
    public var colorEnd: TextStyle.RGBA

    public init(
        isEnabled: Bool = true,
        preset: ParticlePreset = .sparks,
        birthRate: Double = 100.0,
        lifetime: Double = 2.0,
        velocity: Double = 150.0,
        gravity: CGPoint = CGPoint(x: 0, y: 200),
        wind: CGPoint = .zero,
        turbulence: Double = 10.0,
        attraction: Double = 0.0,
        sizeStart: Double = 6.0,
        sizeEnd: Double = 1.0,
        opacityStart: Double = 1.0,
        opacityEnd: Double = 0.0,
        colorStart: TextStyle.RGBA = TextStyle.RGBA(r: 1.0, g: 0.8, b: 0.2, a: 1.0),
        colorEnd: TextStyle.RGBA = TextStyle.RGBA(r: 1.0, g: 0.2, b: 0.0, a: 0.0)
    ) {
        self.isEnabled = isEnabled
        self.preset = preset
        self.birthRate = birthRate
        self.lifetime = lifetime
        self.velocity = velocity
        self.gravity = gravity
        self.wind = wind
        self.turbulence = turbulence
        self.attraction = attraction
        self.sizeStart = sizeStart
        self.sizeEnd = sizeEnd
        self.opacityStart = opacityStart
        self.opacityEnd = opacityEnd
        self.colorStart = colorStart
        self.colorEnd = colorEnd
    }
}
