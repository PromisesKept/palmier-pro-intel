import Foundation

public enum ExpressionEngine {
    /// Evaluates `wiggle(freq, amp)` using smooth pseudo-random noise
    public static func wiggle(freq: Double, amp: Double, time: Double) -> Double {
        let n = noise(time: time * freq)
        return n * amp
    }

    /// Evaluates `oscillate(freq, amp)` sine wave
    public static func oscillate(freq: Double, amp: Double, time: Double) -> Double {
        return sin(2.0 * .pi * freq * time) * amp
    }

    /// Evaluates physical impact `bounce()` formula
    public static func bounce(time: Double, elasticity: Double = 0.6) -> Double {
        let t = max(0.0, time)
        let p = 0.3
        return pow(2.0, -10.0 * t) * abs(sin((t - p / 4.0) * (2.0 * .pi) / p)) * (1.0 + elasticity)
    }

    /// Evaluates `loopOut()` timeline keyframe loop
    public static func loopOut(time: Double, duration: Double, mode: String = "cycle") -> Double {
        guard duration > 0 else { return 0 }
        let progress = time.truncatingRemainder(dividingBy: duration) / duration
        if mode == "pingpong" {
            let cycle = Int(time / duration)
            return cycle % 2 == 0 ? progress : (1.0 - progress)
        }
        return progress
    }

    /// Evaluates `random(min, max)`
    public static func random(min: Double = 0.0, max: Double = 1.0) -> Double {
        return min + Double.random(in: 0.0...1.0) * (max - min)
    }

    /// Smooth 1D Perlin-style noise generator
    public static func noise(time: Double) -> Double {
        let i = floor(time)
        let f = time - i
        let u = f * f * (3.0 - 2.0 * f) // Smoothstep
        let n0 = hash(i)
        let n1 = hash(i + 1.0)
        return n0 + (n1 - n0) * u
    }

    private static func hash(_ n: Double) -> Double {
        let sinVal = sin(n * 12.9898 + 78.233) * 43758.5453123
        return (sinVal - floor(sinVal)) * 2.0 - 1.0
    }
}
