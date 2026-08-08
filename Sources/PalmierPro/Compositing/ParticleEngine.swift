import CoreGraphics
import Foundation

public struct ParticleState {
    public var position: CGPoint
    public var velocity: CGPoint
    public var age: Double
    public var lifetime: Double
    public var size: Double
    public var opacity: Double
    public var color: TextStyle.RGBA
}

public enum ParticleEngine {
    /// Configures ParticleSpec from a preset name
    public static func specForPreset(_ preset: ParticlePreset) -> ParticleSpec {
        switch preset {
        case .dust:
            return ParticleSpec(preset: .dust, birthRate: 30, lifetime: 5.0, velocity: 15.0, gravity: CGPoint(x: 0, y: -5), turbulence: 5.0, sizeStart: 2.0, sizeEnd: 2.0, opacityStart: 0.5, opacityEnd: 0.0)
        case .smoke:
            return ParticleSpec(preset: .smoke, birthRate: 20, lifetime: 4.0, velocity: 40.0, gravity: CGPoint(x: 0, y: -30), turbulence: 15.0, sizeStart: 10.0, sizeEnd: 40.0, opacityStart: 0.6, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 0.8, g: 0.8, b: 0.8, a: 0.6))
        case .sparks:
            return ParticleSpec(preset: .sparks, birthRate: 150, lifetime: 1.5, velocity: 250.0, gravity: CGPoint(x: 0, y: 300), turbulence: 20.0, sizeStart: 5.0, sizeEnd: 1.0, opacityStart: 1.0, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 1.0, g: 0.9, b: 0.3, a: 1.0))
        case .confetti:
            return ParticleSpec(preset: .confetti, birthRate: 80, lifetime: 3.5, velocity: 180.0, gravity: CGPoint(x: 0, y: 150), turbulence: 25.0, sizeStart: 8.0, sizeEnd: 8.0, opacityStart: 1.0, opacityEnd: 0.8)
        case .snow:
            return ParticleSpec(preset: .snow, birthRate: 50, lifetime: 6.0, velocity: 30.0, gravity: CGPoint(x: 0, y: 40), wind: CGPoint(x: 10, y: 0), turbulence: 8.0, sizeStart: 4.0, sizeEnd: 3.0, opacityStart: 0.9, opacityEnd: 0.2, colorStart: TextStyle.RGBA(r: 1.0, g: 1.0, b: 1.0, a: 0.9))
        case .rain:
            return ParticleSpec(preset: .rain, birthRate: 200, lifetime: 1.2, velocity: 500.0, gravity: CGPoint(x: 0, y: 800), wind: CGPoint(x: -50, y: 0), turbulence: 2.0, sizeStart: 2.0, sizeEnd: 1.0, opacityStart: 0.7, opacityEnd: 0.3, colorStart: TextStyle.RGBA(r: 0.7, g: 0.85, b: 1.0, a: 0.7))
        case .fireflies:
            return ParticleSpec(preset: .fireflies, birthRate: 15, lifetime: 4.5, velocity: 20.0, gravity: .zero, turbulence: 30.0, sizeStart: 6.0, sizeEnd: 6.0, opacityStart: 0.2, opacityEnd: 1.0, colorStart: TextStyle.RGBA(r: 0.6, g: 1.0, b: 0.3, a: 1.0))
        }
    }

    /// Advances particle simulation state by dt seconds
    public static func stepSimulation(
        particles: inout [ParticleState],
        spec: ParticleSpec,
        dt: Double,
        emitterPosition: CGPoint
    ) {
        // Spawn new particles based on birthRate
        let spawnCount = Int(spec.birthRate * dt)
        for _ in 0..<spawnCount {
            let angle = Double.random(in: 0...(2.0 * .pi))
            let speed = spec.velocity * Double.random(in: 0.8...1.2)
            let vx = cos(angle) * speed
            let vy = sin(angle) * speed

            particles.append(ParticleState(
                position: emitterPosition,
                velocity: CGPoint(x: vx, y: vy),
                age: 0.0,
                lifetime: spec.lifetime * Double.random(in: 0.8...1.2),
                size: spec.sizeStart,
                opacity: spec.opacityStart,
                color: spec.colorStart
            ))
        }

        // Update active particles
        var surviving: [ParticleState] = []
        for var p in particles {
            p.age += dt
            guard p.age < p.lifetime else { continue }

            let t = p.age / p.lifetime // normalized age (0...1)

            // Integrate forces: Gravity + Wind + Turbulence
            let turbX = (Double.random(in: -1...1)) * spec.turbulence
            let turbY = (Double.random(in: -1...1)) * spec.turbulence

            p.velocity.x += (Double(spec.gravity.x) + Double(spec.wind.x) + turbX) * dt
            p.velocity.y += (Double(spec.gravity.y) + Double(spec.wind.y) + turbY) * dt

            p.position.x += p.velocity.x * dt
            p.position.y += p.velocity.y * dt

            // Lifetime ramps: Size, Opacity, Color
            p.size = spec.sizeStart + (spec.sizeEnd - spec.sizeStart) * t
            p.opacity = spec.opacityStart + (spec.opacityEnd - spec.opacityStart) * t

            surviving.append(p)
        }
        particles = surviving
    }
}
