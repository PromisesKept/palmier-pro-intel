import CoreGraphics
import Foundation
import CoreImage

public struct ParticleState {
    public var position: CGPoint
    public var velocity: CGPoint
    public var age: Double
    public var lifetime: Double
    public var size: Double
    public var opacity: Double
    public var color: TextStyle.RGBA

    public var positionZ: Double = 0
    public var velocityZ: Double = 0
    public var trailPositions: [CGPoint] = []
    public var rotation: Double = 0
    public var rotationVelocity: Double = 0
    public var spriteIndex: Int = 0
}

public enum ParticleEngine {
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
        case .fire:
            return ParticleSpec(preset: .fire, birthRate: 120, lifetime: 1.8, velocity: 120, gravity: CGPoint(x: 0, y: -200), turbulence: 30, sizeStart: 12, sizeEnd: 2, opacityStart: 1.0, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 1, g: 0.5, b: 0.1, a: 1), colorEnd: TextStyle.RGBA(r: 1, g: 0, b: 0, a: 0), gravityZ: 0, rotationEnabled: true)
        case .magic:
            return ParticleSpec(preset: .magic, birthRate: 60, lifetime: 3.0, velocity: 80, gravity: CGPoint(x: 0, y: -20), turbulence: 40, sizeStart: 5, sizeEnd: 1, opacityStart: 1.0, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 0.7, g: 0.2, b: 1.0, a: 1.0), colorEnd: TextStyle.RGBA(r: 0.2, g: 0.5, b: 1.0, a: 0.0), is3D: true, velocityZ: 40, depthFade: true, trailEnabled: true, trailLength: 6)
        case .energy:
            return ParticleSpec(preset: .energy, birthRate: 200, lifetime: 0.8, velocity: 300, gravity: .zero, turbulence: 10, sizeStart: 3, sizeEnd: 1, opacityStart: 1.0, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 0, g: 0.8, b: 1.0, a: 1.0), colorEnd: TextStyle.RGBA(r: 0, g: 0.2, b: 0.8, a: 0.0), is3D: true, velocityZ: 100, trailEnabled: true, trailLength: 4, spriteShape: .line)
        case .smoke3D:
            return ParticleSpec(preset: .smoke3D, birthRate: 20, lifetime: 4.0, velocity: 40.0, gravity: CGPoint(x: 0, y: -30), turbulence: 15.0, sizeStart: 10.0, sizeEnd: 40.0, opacityStart: 0.6, opacityEnd: 0.0, colorStart: TextStyle.RGBA(r: 0.8, g: 0.8, b: 0.8, a: 0.6), is3D: true, velocityZ: 20, depthFade: true, depthRange: 300)
        }
    }

    public static func stepSimulation(
        particles: inout [ParticleState],
        spec: ParticleSpec,
        dt: Double,
        emitterPosition: CGPoint
    ) {
        let spawnCount = Int(spec.birthRate * dt)
        for _ in 0..<spawnCount {
            let angle = Double.random(in: 0...(2.0 * .pi))
            let speed = spec.velocity * Double.random(in: 0.8...1.2)
            let vx = cos(angle) * speed
            let vy = sin(angle) * speed
            let vz = spec.is3D ? (spec.velocityZ * Double.random(in: -1...1)) : 0

            let rotVel = spec.rotationEnabled ? Double.random(in: spec.rotationSpeedMin...spec.rotationSpeedMax) : 0

            particles.append(ParticleState(
                position: emitterPosition,
                velocity: CGPoint(x: vx, y: vy),
                age: 0.0,
                lifetime: spec.lifetime * Double.random(in: 0.8...1.2),
                size: spec.sizeStart,
                opacity: spec.opacityStart,
                color: spec.colorStart,
                positionZ: 0,
                velocityZ: vz,
                trailPositions: [],
                rotation: Double.random(in: 0...(2.0 * .pi)),
                rotationVelocity: rotVel,
                spriteIndex: 0
            ))
        }

        var surviving: [ParticleState] = []
        for var p in particles {
            p.age += dt
            guard p.age < p.lifetime else { continue }

            let t = p.age / p.lifetime

            if spec.trailEnabled {
                p.trailPositions.insert(p.position, at: 0)
                if p.trailPositions.count > spec.trailLength {
                    p.trailPositions.removeLast()
                }
            }

            let turbX = (Double.random(in: -1...1)) * spec.turbulence
            let turbY = (Double.random(in: -1...1)) * spec.turbulence

            p.velocity.x += (Double(spec.gravity.x) + Double(spec.wind.x) + turbX) * dt
            p.velocity.y += (Double(spec.gravity.y) + Double(spec.wind.y) + turbY) * dt
            
            if spec.is3D {
                p.velocityZ += spec.gravityZ * dt
                p.positionZ += p.velocityZ * dt
            }

            p.position.x += p.velocity.x * dt
            p.position.y += p.velocity.y * dt
            
            if spec.rotationEnabled {
                p.rotation += p.rotationVelocity * dt
            }

            p.size = spec.sizeStart + (spec.sizeEnd - spec.sizeStart) * t
            p.opacity = spec.opacityStart + (spec.opacityEnd - spec.opacityStart) * t
            
            let colorStart = spec.colorStart
            let colorEnd = spec.colorEnd
            p.color = TextStyle.RGBA(
                r: colorStart.r + (colorEnd.r - colorStart.r) * t,
                g: colorStart.g + (colorEnd.g - colorStart.g) * t,
                b: colorStart.b + (colorEnd.b - colorStart.b) * t,
                a: colorStart.a + (colorEnd.a - colorStart.a) * t
            )

            surviving.append(p)
        }
        particles = surviving
    }
    
    public static func renderFrame(
        particles: [ParticleState],
        spec: ParticleSpec,
        renderSize: CGSize,
        camera: Camera3D?,
        frame: Int
    ) -> CIImage {
        let width = Int(renderSize.width)
        let height = Int(renderSize.height)
        
        guard width > 0 && height > 0 else { return CIImage.empty() }
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return CIImage.empty() }
        
        let sortedParticles = particles.sorted { $0.positionZ < $1.positionZ }
        
        let focalLength = 500.0 / tan(45.0 * .pi / 180.0)
        
        let camOffsetX = (camera != nil && spec.respondToCamera) ? (camera!.position.x * spec.cameraParallaxScale * renderSize.width) : 0
        let camOffsetY = (camera != nil && spec.respondToCamera) ? (camera!.position.y * spec.cameraParallaxScale * renderSize.height) : 0
        
        for p in sortedParticles {
            let scale: Double
            if spec.is3D {
                let z = p.positionZ + focalLength
                scale = z > 0 ? (focalLength / z) : 0.001
            } else {
                scale = 1.0
            }
            
            var opacityFade: Double = 1.0
            if spec.is3D && spec.depthFade {
                opacityFade = 1.0 - min(max(abs(p.positionZ) / spec.depthRange, 0.0), 1.0)
            }
            
            let finalOpacity = p.opacity * opacityFade * p.color.a
            guard finalOpacity > 0.01 else { continue }
            
            let renderX = p.position.x * renderSize.width + camOffsetX
            let renderY = p.position.y * renderSize.height + camOffsetY
            
            let particleSize = min(max(p.size * scale, 0.5), 200.0)
            
            context.saveGState()
            
            context.setFillColor(red: p.color.r, green: p.color.g, blue: p.color.b, alpha: finalOpacity)
            context.setStrokeColor(red: p.color.r, green: p.color.g, blue: p.color.b, alpha: finalOpacity)
            context.setLineWidth(particleSize / 4.0)
            
            context.translateBy(x: renderX, y: renderY)
            context.rotate(by: p.rotation)
            
            let rect = CGRect(x: -particleSize/2, y: -particleSize/2, width: particleSize, height: particleSize)
            
            switch spec.spriteShape {
            case .circle:
                context.fillEllipse(in: rect)
            case .square:
                context.fill(rect)
            case .ring:
                context.strokeEllipse(in: rect.insetBy(dx: particleSize/8, dy: particleSize/8))
            case .line:
                let lineRect = CGRect(x: -particleSize/2, y: -particleSize/8, width: particleSize, height: particleSize/4)
                context.fill(lineRect)
            case .cross:
                let hRect = CGRect(x: -particleSize/2, y: -particleSize/8, width: particleSize, height: particleSize/4)
                let vRect = CGRect(x: -particleSize/8, y: -particleSize/2, width: particleSize/4, height: particleSize)
                context.fill(hRect)
                context.fill(vRect)
            case .triangle:
                context.beginPath()
                context.move(to: CGPoint(x: 0, y: particleSize/2))
                context.addLine(to: CGPoint(x: -particleSize/2, y: -particleSize/2))
                context.addLine(to: CGPoint(x: particleSize/2, y: -particleSize/2))
                context.closePath()
                context.fillPath()
            case .star:
                context.beginPath()
                for i in 0..<5 {
                    let angle = Double(i) * 4.0 * .pi / 5.0 - .pi / 2.0
                    let pt = CGPoint(x: cos(angle) * particleSize/2, y: sin(angle) * particleSize/2)
                    if i == 0 { context.move(to: pt) } else { context.addLine(to: pt) }
                }
                context.closePath()
                context.fillPath()
            }
            context.restoreGState()
            
            if spec.trailEnabled {
                for (i, tPos) in p.trailPositions.enumerated() {
                    let t = Double(i) / Double(spec.trailLength)
                    let tOpacity = finalOpacity * (spec.trailOpacityFade ? (1.0 - t) : 1.0)
                    let tSize = particleSize * (1.0 - t * 0.5)
                    guard tOpacity > 0.01 else { continue }
                    
                    let trX = tPos.x * renderSize.width + camOffsetX
                    let trY = tPos.y * renderSize.height + camOffsetY
                    
                    context.saveGState()
                    context.setFillColor(red: p.color.r, green: p.color.g, blue: p.color.b, alpha: tOpacity)
                    context.translateBy(x: trX, y: trY)
                    
                    let tRect = CGRect(x: -tSize/2, y: -tSize/2, width: tSize, height: tSize)
                    context.fillEllipse(in: tRect)
                    context.restoreGState()
                }
            }
        }
        
        if let cgImage = context.makeImage() {
            return CIImage(cgImage: cgImage)
        }
        return CIImage.empty()
    }
}
