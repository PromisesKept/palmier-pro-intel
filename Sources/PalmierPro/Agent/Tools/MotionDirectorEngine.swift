import CoreGraphics
import Foundation

public enum EnterDirection: String, Codable, Sendable, CaseIterable {
    case left, right, top, bottom, center
}

public enum ExitDirection: String, Codable, Sendable, CaseIterable {
    case left, right, top, bottom, center
}

public enum ScaleStyle: String, Codable, Sendable, CaseIterable {
    case punchIn, popIn, growIn, shrinkIn, shrinkOut, growOut
}

public enum CameraStyle: String, Codable, Sendable, CaseIterable {
    case push, pull, orbit, shake, dolly
}

public enum EnergyLevel: String, Codable, Sendable, CaseIterable {
    case calm, medium, energetic, explosive
}

public enum EasingStyle: String, Codable, Sendable, CaseIterable {
    case easeIn, easeOut, easeInOut, spring, bounce, linear
}

public struct MotionIntent: Codable, Sendable, Equatable {
    public var enterFrom: EnterDirection?
    public var exitTo: ExitDirection?
    public var entranceDurationFraction: Double   // 0...1 of clip duration
    public var exitDurationFraction: Double       // 0...1 of clip duration
    public var scaleEntrance: ScaleStyle?
    public var scaleExit: ScaleStyle?
    public var rotation: Double?   // total rotation degrees during entrance
    public var bounce: Bool
    public var elasticOvershoot: Double   // 0...1 (0 = none)
    public var elasticSettleFrames: Int   // frames for overshoot to settle
    public var shake: Bool
    public var shakeAmplitude: Double     // px
    public var shakeFrames: Int
    public var motionBlur: Bool
    public var cameraStyle: CameraStyle?
    public var energyLevel: EnergyLevel   // calm, medium, energetic, explosive
    public var easing: EasingStyle

    public init(
        enterFrom: EnterDirection? = nil,
        exitTo: ExitDirection? = nil,
        entranceDurationFraction: Double = 0.25,
        exitDurationFraction: Double = 0.25,
        scaleEntrance: ScaleStyle? = nil,
        scaleExit: ScaleStyle? = nil,
        rotation: Double? = nil,
        bounce: Bool = false,
        elasticOvershoot: Double = 0,
        elasticSettleFrames: Int = 0,
        shake: Bool = false,
        shakeAmplitude: Double = 0,
        shakeFrames: Int = 0,
        motionBlur: Bool = false,
        cameraStyle: CameraStyle? = nil,
        energyLevel: EnergyLevel = .medium,
        easing: EasingStyle = .easeInOut
    ) {
        self.enterFrom = enterFrom
        self.exitTo = exitTo
        self.entranceDurationFraction = entranceDurationFraction
        self.exitDurationFraction = exitDurationFraction
        self.scaleEntrance = scaleEntrance
        self.scaleExit = scaleExit
        self.rotation = rotation
        self.bounce = bounce
        self.elasticOvershoot = elasticOvershoot
        self.elasticSettleFrames = elasticSettleFrames
        self.shake = shake
        self.shakeAmplitude = shakeAmplitude
        self.shakeFrames = shakeFrames
        self.motionBlur = motionBlur
        self.cameraStyle = cameraStyle
        self.energyLevel = energyLevel
        self.easing = easing
    }

    private enum CodingKeys: String, CodingKey {
        case enterFrom, exitTo, entranceDurationFraction, exitDurationFraction
        case scaleEntrance, scaleExit, rotation, bounce, elasticOvershoot, elasticSettleFrames
        case shake, shakeAmplitude, shakeFrames, motionBlur, cameraStyle, energyLevel, easing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.enterFrom = try? c.decode(EnterDirection.self, forKey: .enterFrom)
        self.exitTo = try? c.decode(ExitDirection.self, forKey: .exitTo)
        self.entranceDurationFraction = (try? c.decode(Double.self, forKey: .entranceDurationFraction)) ?? 0.25
        self.exitDurationFraction = (try? c.decode(Double.self, forKey: .exitDurationFraction)) ?? 0.25
        self.scaleEntrance = try? c.decode(ScaleStyle.self, forKey: .scaleEntrance)
        self.scaleExit = try? c.decode(ScaleStyle.self, forKey: .scaleExit)
        self.rotation = try? c.decode(Double.self, forKey: .rotation)
        self.bounce = (try? c.decode(Bool.self, forKey: .bounce)) ?? false
        self.elasticOvershoot = (try? c.decode(Double.self, forKey: .elasticOvershoot)) ?? 0
        self.elasticSettleFrames = (try? c.decode(Int.self, forKey: .elasticSettleFrames)) ?? 0
        self.shake = (try? c.decode(Bool.self, forKey: .shake)) ?? false
        self.shakeAmplitude = (try? c.decode(Double.self, forKey: .shakeAmplitude)) ?? 0
        self.shakeFrames = (try? c.decode(Int.self, forKey: .shakeFrames)) ?? 0
        self.motionBlur = (try? c.decode(Bool.self, forKey: .motionBlur)) ?? false
        self.cameraStyle = try? c.decode(CameraStyle.self, forKey: .cameraStyle)
        self.energyLevel = (try? c.decode(EnergyLevel.self, forKey: .energyLevel)) ?? .medium
        self.easing = (try? c.decode(EasingStyle.self, forKey: .easing)) ?? .easeInOut
    }
}

public struct PositionKeyframeSummary: Codable, Sendable, Equatable {
    public var frame: Int
    public var x: Double
    public var y: Double
    public var easing: String

    private enum CodingKeys: String, CodingKey { case frame, x, y, easing }

    public init(frame: Int, x: Double, y: Double, easing: String) {
        self.frame = frame
        self.x = x
        self.y = y
        self.easing = easing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.frame = (try? c.decode(Int.self, forKey: .frame)) ?? 0
        self.x = (try? c.decode(Double.self, forKey: .x)) ?? 0
        self.y = (try? c.decode(Double.self, forKey: .y)) ?? 0
        self.easing = (try? c.decode(String.self, forKey: .easing)) ?? "smooth"
    }
}

public struct ScaleKeyframeSummary: Codable, Sendable, Equatable {
    public var frame: Int
    public var width: Double
    public var height: Double
    public var easing: String

    private enum CodingKeys: String, CodingKey { case frame, width, height, easing }

    public init(frame: Int, width: Double, height: Double, easing: String) {
        self.frame = frame
        self.width = width
        self.height = height
        self.easing = easing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.frame = (try? c.decode(Int.self, forKey: .frame)) ?? 0
        self.width = (try? c.decode(Double.self, forKey: .width)) ?? 1
        self.height = (try? c.decode(Double.self, forKey: .height)) ?? 1
        self.easing = (try? c.decode(String.self, forKey: .easing)) ?? "smooth"
    }
}

public struct RotationKeyframeSummary: Codable, Sendable, Equatable {
    public var frame: Int
    public var degrees: Double
    public var easing: String

    private enum CodingKeys: String, CodingKey { case frame, degrees, easing }

    public init(frame: Int, degrees: Double, easing: String) {
        self.frame = frame
        self.degrees = degrees
        self.easing = easing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.frame = (try? c.decode(Int.self, forKey: .frame)) ?? 0
        self.degrees = (try? c.decode(Double.self, forKey: .degrees)) ?? 0
        self.easing = (try? c.decode(String.self, forKey: .easing)) ?? "smooth"
    }
}

public struct OpacityKeyframeSummary: Codable, Sendable, Equatable {
    public var frame: Int
    public var opacity: Double
    public var easing: String

    private enum CodingKeys: String, CodingKey { case frame, opacity, easing }

    public init(frame: Int, opacity: Double, easing: String) {
        self.frame = frame
        self.opacity = opacity
        self.easing = easing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.frame = (try? c.decode(Int.self, forKey: .frame)) ?? 0
        self.opacity = (try? c.decode(Double.self, forKey: .opacity)) ?? 1.0
        self.easing = (try? c.decode(String.self, forKey: .easing)) ?? "smooth"
    }
}

public struct EffectApplySummary: Codable, Sendable, Equatable {
    public var type: String
    public var params: [String: Double]

    private enum CodingKeys: String, CodingKey { case type, params }

    public init(type: String, params: [String: Double]) {
        self.type = type
        self.params = params
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.type = (try? c.decode(String.self, forKey: .type)) ?? ""
        self.params = (try? c.decode([String: Double].self, forKey: .params)) ?? [:]
    }
}

public struct MotionPlan: Codable, Sendable, Equatable {
    public var positionKeyframes: [PositionKeyframeSummary]
    public var scaleKeyframes: [ScaleKeyframeSummary]
    public var rotationKeyframes: [RotationKeyframeSummary]
    public var opacityKeyframes: [OpacityKeyframeSummary]
    public var motionBlurAngle: Double?
    public var motionBlurEnabled: Bool
    public var effectsToApply: [EffectApplySummary]
    public var description: String

    public init(
        positionKeyframes: [PositionKeyframeSummary] = [],
        scaleKeyframes: [ScaleKeyframeSummary] = [],
        rotationKeyframes: [RotationKeyframeSummary] = [],
        opacityKeyframes: [OpacityKeyframeSummary] = [],
        motionBlurAngle: Double? = nil,
        motionBlurEnabled: Bool = false,
        effectsToApply: [EffectApplySummary] = [],
        description: String = "Generated motion plan."
    ) {
        self.positionKeyframes = positionKeyframes
        self.scaleKeyframes = scaleKeyframes
        self.rotationKeyframes = rotationKeyframes
        self.opacityKeyframes = opacityKeyframes
        self.motionBlurAngle = motionBlurAngle
        self.motionBlurEnabled = motionBlurEnabled
        self.effectsToApply = effectsToApply
        self.description = description
    }

    private enum CodingKeys: String, CodingKey {
        case positionKeyframes, scaleKeyframes, rotationKeyframes, opacityKeyframes
        case motionBlurAngle, motionBlurEnabled, effectsToApply, description
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.positionKeyframes = (try? c.decode([PositionKeyframeSummary].self, forKey: .positionKeyframes)) ?? []
        self.scaleKeyframes = (try? c.decode([ScaleKeyframeSummary].self, forKey: .scaleKeyframes)) ?? []
        self.rotationKeyframes = (try? c.decode([RotationKeyframeSummary].self, forKey: .rotationKeyframes)) ?? []
        self.opacityKeyframes = (try? c.decode([OpacityKeyframeSummary].self, forKey: .opacityKeyframes)) ?? []
        self.motionBlurAngle = try? c.decode(Double.self, forKey: .motionBlurAngle)
        self.motionBlurEnabled = (try? c.decode(Bool.self, forKey: .motionBlurEnabled)) ?? false
        self.effectsToApply = (try? c.decode([EffectApplySummary].self, forKey: .effectsToApply)) ?? []
        self.description = (try? c.decode(String.self, forKey: .description)) ?? "Generated motion plan."
    }
}

public enum MotionDirectorEngine {
    /// Parse natural-language description -> MotionIntent
    public static func parseIntent(_ description: String) -> MotionIntent {
        let text = description.lowercased()

        var intent = MotionIntent(
            enterFrom: nil,
            exitTo: nil,
            entranceDurationFraction: 0.25,
            exitDurationFraction: 0.25,
            scaleEntrance: nil,
            scaleExit: nil,
            rotation: nil,
            bounce: false,
            elasticOvershoot: 0,
            elasticSettleFrames: 0,
            shake: false,
            shakeAmplitude: 0,
            shakeFrames: 0,
            motionBlur: false,
            cameraStyle: nil,
            energyLevel: .medium,
            easing: .easeInOut
        )

        // Entrance direction
        if text.contains("left") && !text.contains("exit left") && !text.contains("out left") {
            intent.enterFrom = .left
        } else if text.contains("right") && !text.contains("exit right") && !text.contains("out right") {
            intent.enterFrom = .right
        } else if (text.contains("top") || text.contains("above")) && !text.contains("exit top") {
            intent.enterFrom = .top
        } else if (text.contains("bottom") || text.contains("below")) && !text.contains("exit bottom") {
            intent.enterFrom = .bottom
        } else if text.contains("center") && !text.contains("exit center") {
            intent.enterFrom = .center
        }

        // Exit direction
        if text.contains("exit left") || text.contains("out left") || text.contains("fly out left") {
            intent.exitTo = .left
        } else if text.contains("exit right") || text.contains("out right") || text.contains("fly out right") {
            intent.exitTo = .right
        } else if text.contains("exit top") || text.contains("out top") || text.contains("fly out top") {
            intent.exitTo = .top
        } else if text.contains("exit bottom") || text.contains("out bottom") || text.contains("fly out bottom") {
            intent.exitTo = .bottom
        } else if text.contains("exit center") {
            intent.exitTo = .center
        }

        // Duration / Speed
        if text.contains("fast") || text.contains("quick") || text.contains("swift") || text.contains("rapid") {
            intent.entranceDurationFraction = 0.15
            intent.motionBlur = true
        } else if text.contains("slow") || text.contains("gradual") || text.contains("gentle") {
            intent.entranceDurationFraction = 0.4
        } else if text.contains("dramatic") || text.contains("cinematic") {
            intent.entranceDurationFraction = 0.5
        }

        // Scale styles
        if text.contains("punch") {
            intent.scaleEntrance = .punchIn
        } else if text.contains("pop") {
            intent.scaleEntrance = .popIn
        } else if text.contains("grow in") || text.contains("zoom in") || text.contains("grow") {
            intent.scaleEntrance = .growIn
        } else if text.contains("shrink in") || text.contains("zoom out") || text.contains("shrink") {
            intent.scaleEntrance = .shrinkIn
        }

        if text.contains("shrink out") {
            intent.scaleExit = .shrinkOut
        } else if text.contains("grow out") {
            intent.scaleExit = .growOut
        }

        // Elastic / Spring
        if text.contains("elastic") || text.contains("spring") || text.contains("overshoot") || text.contains("snap") || text.contains("rebound") {
            intent.elasticOvershoot = 0.15
            intent.elasticSettleFrames = 6
            intent.easing = .spring
        }

        if text.contains("bounce") {
            intent.bounce = true
            intent.elasticOvershoot = 0.2
            intent.elasticSettleFrames = 8
            intent.easing = .bounce
        }

        // Shake
        if text.contains("shake") || text.contains("shudder") || text.contains("vibrate") || text.contains("jiggle") || text.contains("camera shake") {
            intent.shake = true
            intent.shakeAmplitude = 20
            intent.shakeFrames = 6
        }

        // Rotation
        if text.contains("spin") || text.contains("rotate") || text.contains("whip") || text.contains("twirl") || text.contains("flip") {
            if text.contains("whip") {
                intent.rotation = 360
                intent.motionBlur = true
            } else if text.contains("twirl") || text.contains("flip") {
                intent.rotation = 90
            } else {
                intent.rotation = 180
            }
        }

        // Energy levels
        if text.contains("explosive") || text.contains("intense") || text.contains("extreme") {
            intent.energyLevel = .explosive
        } else if text.contains("energetic") || text.contains("dynamic") || text.contains("punchy") {
            intent.energyLevel = .energetic
        } else if text.contains("calm") || text.contains("smooth") || text.contains("subtle") || text.contains("soft") {
            intent.energyLevel = .calm
        }

        // Camera style
        if text.contains("push") {
            intent.cameraStyle = .push
        } else if text.contains("pull") {
            intent.cameraStyle = .pull
        } else if text.contains("orbit") {
            intent.cameraStyle = .orbit
        } else if text.contains("dolly") {
            intent.cameraStyle = .dolly
        } else if text.contains("cinematic") {
            intent.cameraStyle = .push
            intent.easing = .easeInOut
            intent.motionBlur = true
        }

        // Easing overrides
        if text.contains("spring") {
            intent.easing = .spring
        } else if text.contains("bounce") {
            intent.easing = .bounce
        } else if text.contains("linear") {
            intent.easing = .linear
        } else if text.contains("ease in out") || text.contains("ease-in-out") {
            intent.easing = .easeInOut
        } else if text.contains("ease in") || text.contains("ease-in") {
            intent.easing = .easeIn
        } else if text.contains("ease out") || text.contains("ease-out") {
            intent.easing = .easeOut
        }

        // Motion Blur
        if text.contains("blur") || text.contains("motion blur") {
            intent.motionBlur = true
        }

        return intent
    }

    /// Generate keyframe plan from intent + clip
    public static func generatePlan(intent: MotionIntent, clip: Clip, fps: Int) -> MotionPlan {
        var plan = MotionPlan(
            positionKeyframes: [],
            scaleKeyframes: [],
            rotationKeyframes: [],
            opacityKeyframes: [],
            motionBlurAngle: nil,
            motionBlurEnabled: intent.motionBlur,
            effectsToApply: [],
            description: ""
        )

        let clipLength = max(1, clip.durationFrames)
        let enterDurationFrames = max(1, Int(Double(clipLength) * intent.entranceDurationFraction))
        let exitDurationFrames = max(1, Int(Double(clipLength) * intent.exitDurationFraction))
        let easeStr = String(describing: intent.easing)

        let baseTLX = clip.transform.centerX - clip.transform.width / 2.0
        let baseTLY = clip.transform.centerY - clip.transform.height / 2.0
        let endX = baseTLX
        let endY = baseTLY

        // Position entrance
        if let enterDir = intent.enterFrom {
            let distX = max(1.0, clip.transform.width)
            let distY = max(1.0, clip.transform.height)
            var startX = endX
            var startY = endY

            switch enterDir {
            case .left:   startX = endX - distX
            case .right:  startX = endX + distX
            case .top:    startY = endY - distY
            case .bottom: startY = endY + distY
            case .center: break
            }

            plan.positionKeyframes.append(PositionKeyframeSummary(frame: 0, x: startX, y: startY, easing: easeStr))

            if intent.elasticOvershoot > 0 {
                let overX = endX + (endX - startX) * intent.elasticOvershoot
                let overY = endY + (endY - startY) * intent.elasticOvershoot
                let overFrame = min(clipLength - 1, enterDurationFrames)
                let settleFrame = min(clipLength, enterDurationFrames + intent.elasticSettleFrames)
                plan.positionKeyframes.append(PositionKeyframeSummary(frame: overFrame, x: overX, y: overY, easing: "easeOut"))
                plan.positionKeyframes.append(PositionKeyframeSummary(frame: settleFrame, x: endX, y: endY, easing: "easeOut"))
            } else {
                plan.positionKeyframes.append(PositionKeyframeSummary(frame: enterDurationFrames, x: endX, y: endY, easing: easeStr))
            }

            if intent.motionBlur {
                switch enterDir {
                case .left, .right: plan.motionBlurAngle = 0
                case .top, .bottom: plan.motionBlurAngle = 90
                case .center: plan.motionBlurAngle = nil
                }
            }
        }

        // Position exit
        if let exitDir = intent.exitTo {
            let exitStartFrame = max(0, clipLength - exitDurationFrames)
            let distX = max(1.0, clip.transform.width)
            let distY = max(1.0, clip.transform.height)
            var exitX = endX
            var exitY = endY

            switch exitDir {
            case .left:   exitX = endX - distX
            case .right:  exitX = endX + distX
            case .top:    exitY = endY - distY
            case .bottom: exitY = endY + distY
            case .center: break
            }

            if plan.positionKeyframes.isEmpty || plan.positionKeyframes.last!.frame < exitStartFrame {
                plan.positionKeyframes.append(PositionKeyframeSummary(frame: exitStartFrame, x: endX, y: endY, easing: easeStr))
            }
            plan.positionKeyframes.append(PositionKeyframeSummary(frame: clipLength, x: exitX, y: exitY, easing: easeStr))
        }

        // Shake
        if intent.shake {
            let amplitude = intent.shakeAmplitude / 1000.0
            let shakeStart = plan.positionKeyframes.last?.frame ?? 0
            for i in 0..<intent.shakeFrames {
                let f = min(clipLength, shakeStart + i * 2)
                let dx = (i % 2 == 0 ? amplitude : -amplitude)
                let dy = (i % 3 == 0 ? amplitude : -amplitude / 2.0)
                plan.positionKeyframes.append(PositionKeyframeSummary(frame: f, x: endX + dx, y: endY + dy, easing: "linear"))
            }
            let shakeEnd = min(clipLength, shakeStart + intent.shakeFrames * 2)
            plan.positionKeyframes.append(PositionKeyframeSummary(frame: shakeEnd, x: endX, y: endY, easing: "linear"))
        }

        // Scale
        let baseW = clip.transform.width
        let baseH = clip.transform.height

        if let scaleStyle = intent.scaleEntrance {
            switch scaleStyle {
            case .punchIn:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: 0, height: 0, easing: easeStr))
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: enterDurationFrames, width: baseW * 1.15, height: baseH * 1.15, easing: easeStr))
                let settle = min(clipLength, enterDurationFrames + 6)
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: settle, width: baseW, height: baseH, easing: "easeOut"))
            case .popIn:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: 0, height: 0, easing: easeStr))
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: enterDurationFrames, width: baseW * 1.08, height: baseH * 1.08, easing: easeStr))
                let settle = min(clipLength, enterDurationFrames + 3)
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: settle, width: baseW, height: baseH, easing: "easeOut"))
            case .growIn:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: baseW * 0.4, height: baseH * 0.4, easing: easeStr))
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: enterDurationFrames, width: baseW, height: baseH, easing: easeStr))
            case .shrinkIn:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: baseW * 1.8, height: baseH * 1.8, easing: easeStr))
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: enterDurationFrames, width: baseW, height: baseH, easing: easeStr))
            case .growOut, .shrinkOut: break
            }
        }

        if let scaleExit = intent.scaleExit {
            let exitStartFrame = max(0, clipLength - exitDurationFrames)
            if plan.scaleKeyframes.isEmpty || plan.scaleKeyframes.last!.frame < exitStartFrame {
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: exitStartFrame, width: baseW, height: baseH, easing: easeStr))
            }
            switch scaleExit {
            case .shrinkOut:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: clipLength, width: 0, height: 0, easing: easeStr))
            case .growOut:
                plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: clipLength, width: baseW * 1.8, height: baseH * 1.8, easing: easeStr))
            default: break
            }
        }

        if intent.cameraStyle == .push && plan.scaleKeyframes.isEmpty {
            plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: baseW, height: baseH, easing: "easeInOut"))
            plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: clipLength, width: baseW * 1.15, height: baseH * 1.15, easing: "easeInOut"))
        } else if intent.cameraStyle == .pull && plan.scaleKeyframes.isEmpty {
            plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: 0, width: baseW * 1.15, height: baseH * 1.15, easing: "easeInOut"))
            plan.scaleKeyframes.append(ScaleKeyframeSummary(frame: clipLength, width: baseW, height: baseH, easing: "easeInOut"))
        }

        // Rotation
        if let deg = intent.rotation {
            let baseRot = clip.transform.rotation
            plan.rotationKeyframes.append(RotationKeyframeSummary(frame: 0, degrees: baseRot - deg, easing: easeStr))
            plan.rotationKeyframes.append(RotationKeyframeSummary(frame: enterDurationFrames, degrees: baseRot, easing: easeStr))
        }

        // Opacity
        if intent.enterFrom != nil || intent.scaleEntrance != nil || intent.rotation != nil {
            plan.opacityKeyframes.append(OpacityKeyframeSummary(frame: 0, opacity: 0.0, easing: easeStr))
            plan.opacityKeyframes.append(OpacityKeyframeSummary(frame: enterDurationFrames, opacity: clip.opacity, easing: easeStr))
        }

        if intent.exitTo != nil || intent.scaleExit != nil {
            let exitStartFrame = max(0, clipLength - exitDurationFrames)
            if plan.opacityKeyframes.isEmpty || plan.opacityKeyframes.last!.frame < exitStartFrame {
                plan.opacityKeyframes.append(OpacityKeyframeSummary(frame: exitStartFrame, opacity: clip.opacity, easing: easeStr))
            }
            plan.opacityKeyframes.append(OpacityKeyframeSummary(frame: clipLength, opacity: 0.0, easing: easeStr))
        }

        // Effects & Energy
        switch intent.energyLevel {
        case .explosive:
            plan.effectsToApply.append(EffectApplySummary(type: "glow", params: ["intensity": 0.3]))
            plan.motionBlurEnabled = true
        case .energetic:
            plan.motionBlurEnabled = true
        default: break
        }

        plan.description = "Motion plan generated (entrance: \(intent.enterFrom?.rawValue ?? "none"), exit: \(intent.exitTo?.rawValue ?? "none"), duration: \(enterDurationFrames)f, easing: \(intent.easing.rawValue), energy: \(intent.energyLevel.rawValue))."

        return plan
    }

    /// Apply motion plan keyframes to clip
    public static func applyPlan(_ plan: MotionPlan, to clip: inout Clip) {
        func toInterpolation(_ easingStr: String) -> Interpolation {
            switch easingStr.lowercased() {
            case "spring": return .spring
            case "bounce": return .bounce
            case "linear": return .linear
            case "overshoot": return .overshoot
            case "hold", "step": return .hold
            default: return .smooth
            }
        }

        if !plan.positionKeyframes.isEmpty {
            var track = KeyframeTrack<AnimPair>()
            for kf in plan.positionKeyframes {
                track.upsert(Keyframe(frame: kf.frame, value: AnimPair(a: kf.x, b: kf.y), interpolationOut: toInterpolation(kf.easing)))
            }
            clip.positionTrack = track
        }

        if !plan.scaleKeyframes.isEmpty {
            var track = KeyframeTrack<AnimPair>()
            for kf in plan.scaleKeyframes {
                track.upsert(Keyframe(frame: kf.frame, value: AnimPair(a: kf.width, b: kf.height), interpolationOut: toInterpolation(kf.easing)))
            }
            clip.scaleTrack = track
        }

        if !plan.rotationKeyframes.isEmpty {
            var track = KeyframeTrack<Double>()
            for kf in plan.rotationKeyframes {
                track.upsert(Keyframe(frame: kf.frame, value: kf.degrees, interpolationOut: toInterpolation(kf.easing)))
            }
            clip.rotationTrack = track
        }

        if !plan.opacityKeyframes.isEmpty {
            var track = KeyframeTrack<Double>()
            for kf in plan.opacityKeyframes {
                track.upsert(Keyframe(frame: kf.frame, value: kf.opacity, interpolationOut: toInterpolation(kf.easing)))
            }
            clip.opacityTrack = track
        }

        if plan.motionBlurEnabled {
            clip.motionBlur = MotionBlurSpec(
                isEnabled: true,
                shutterAngle: plan.motionBlurAngle ?? 180.0
            )
        }

        if !plan.effectsToApply.isEmpty {
            var currentEffects = clip.effects ?? []
            for fx in plan.effectsToApply {
                let effect = Effect.make(fx.type, fx.params)
                currentEffects.append(effect)
            }
            clip.effects = currentEffects
        }
    }
}
