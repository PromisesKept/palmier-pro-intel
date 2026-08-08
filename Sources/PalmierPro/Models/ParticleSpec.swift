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
    case smoke3D
    case fire
    case magic
    case energy
}

public enum ParticleSpriteShape: String, Codable, Sendable, CaseIterable {
    case circle
    case square
    case triangle
    case star
    case cross
    case ring
    case line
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

    // 3D
    public var is3D: Bool
    public var velocityZ: Double
    public var gravityZ: Double
    public var depthFade: Bool
    public var depthRange: Double

    // Trails
    public var trailEnabled: Bool
    public var trailLength: Int
    public var trailOpacityFade: Bool

    // Sprites
    public var spriteShape: ParticleSpriteShape

    // Rotation
    public var rotationEnabled: Bool
    public var rotationSpeedMin: Double
    public var rotationSpeedMax: Double

    // Camera interaction
    public var respondToCamera: Bool
    public var cameraParallaxScale: Double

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
        colorEnd: TextStyle.RGBA = TextStyle.RGBA(r: 1.0, g: 0.2, b: 0.0, a: 0.0),
        is3D: Bool = false,
        velocityZ: Double = 0,
        gravityZ: Double = 0,
        depthFade: Bool = false,
        depthRange: Double = 500,
        trailEnabled: Bool = false,
        trailLength: Int = 8,
        trailOpacityFade: Bool = false,
        spriteShape: ParticleSpriteShape = .circle,
        rotationEnabled: Bool = false,
        rotationSpeedMin: Double = -3.0,
        rotationSpeedMax: Double = 3.0,
        respondToCamera: Bool = false,
        cameraParallaxScale: Double = 0.5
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
        self.is3D = is3D
        self.velocityZ = velocityZ
        self.gravityZ = gravityZ
        self.depthFade = depthFade
        self.depthRange = depthRange
        self.trailEnabled = trailEnabled
        self.trailLength = trailLength
        self.trailOpacityFade = trailOpacityFade
        self.spriteShape = spriteShape
        self.rotationEnabled = rotationEnabled
        self.rotationSpeedMin = rotationSpeedMin
        self.rotationSpeedMax = rotationSpeedMax
        self.respondToCamera = respondToCamera
        self.cameraParallaxScale = cameraParallaxScale
    }

    enum CodingKeys: String, CodingKey {
        case isEnabled, preset, birthRate, lifetime, velocity, gravity, wind, turbulence, attraction, sizeStart, sizeEnd, opacityStart, opacityEnd, colorStart, colorEnd
        case is3D, velocityZ, gravityZ, depthFade, depthRange
        case trailEnabled, trailLength, trailOpacityFade
        case spriteShape
        case rotationEnabled, rotationSpeedMin, rotationSpeedMax
        case respondToCamera, cameraParallaxScale
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.preset = try container.decodeIfPresent(ParticlePreset.self, forKey: .preset) ?? .sparks
        self.birthRate = try container.decodeIfPresent(Double.self, forKey: .birthRate) ?? 100.0
        self.lifetime = try container.decodeIfPresent(Double.self, forKey: .lifetime) ?? 2.0
        self.velocity = try container.decodeIfPresent(Double.self, forKey: .velocity) ?? 150.0
        self.gravity = try container.decodeIfPresent(CGPoint.self, forKey: .gravity) ?? CGPoint(x: 0, y: 200)
        self.wind = try container.decodeIfPresent(CGPoint.self, forKey: .wind) ?? .zero
        self.turbulence = try container.decodeIfPresent(Double.self, forKey: .turbulence) ?? 10.0
        self.attraction = try container.decodeIfPresent(Double.self, forKey: .attraction) ?? 0.0
        self.sizeStart = try container.decodeIfPresent(Double.self, forKey: .sizeStart) ?? 6.0
        self.sizeEnd = try container.decodeIfPresent(Double.self, forKey: .sizeEnd) ?? 1.0
        self.opacityStart = try container.decodeIfPresent(Double.self, forKey: .opacityStart) ?? 1.0
        self.opacityEnd = try container.decodeIfPresent(Double.self, forKey: .opacityEnd) ?? 0.0
        self.colorStart = try container.decodeIfPresent(TextStyle.RGBA.self, forKey: .colorStart) ?? TextStyle.RGBA(r: 1.0, g: 0.8, b: 0.2, a: 1.0)
        self.colorEnd = try container.decodeIfPresent(TextStyle.RGBA.self, forKey: .colorEnd) ?? TextStyle.RGBA(r: 1.0, g: 0.2, b: 0.0, a: 0.0)

        self.is3D = try container.decodeIfPresent(Bool.self, forKey: .is3D) ?? false
        self.velocityZ = try container.decodeIfPresent(Double.self, forKey: .velocityZ) ?? 0
        self.gravityZ = try container.decodeIfPresent(Double.self, forKey: .gravityZ) ?? 0
        self.depthFade = try container.decodeIfPresent(Bool.self, forKey: .depthFade) ?? false
        self.depthRange = try container.decodeIfPresent(Double.self, forKey: .depthRange) ?? 500

        self.trailEnabled = try container.decodeIfPresent(Bool.self, forKey: .trailEnabled) ?? false
        self.trailLength = try container.decodeIfPresent(Int.self, forKey: .trailLength) ?? 8
        self.trailOpacityFade = try container.decodeIfPresent(Bool.self, forKey: .trailOpacityFade) ?? false

        self.spriteShape = try container.decodeIfPresent(ParticleSpriteShape.self, forKey: .spriteShape) ?? .circle

        self.rotationEnabled = try container.decodeIfPresent(Bool.self, forKey: .rotationEnabled) ?? false
        self.rotationSpeedMin = try container.decodeIfPresent(Double.self, forKey: .rotationSpeedMin) ?? -3.0
        self.rotationSpeedMax = try container.decodeIfPresent(Double.self, forKey: .rotationSpeedMax) ?? 3.0

        self.respondToCamera = try container.decodeIfPresent(Bool.self, forKey: .respondToCamera) ?? false
        self.cameraParallaxScale = try container.decodeIfPresent(Double.self, forKey: .cameraParallaxScale) ?? 0.5
    }
}
