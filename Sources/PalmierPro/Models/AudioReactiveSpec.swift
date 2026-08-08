import Foundation

enum AudioReactiveFrequencyBand: Codable, Sendable, Equatable {
    case bass
    case midrange
    case treble
    case custom(minHz: Double, maxHz: Double)

    var rangeHz: ClosedRange<Double> {
        switch self {
        case .bass:
            return 20.0...250.0
        case .midrange:
            return 250.0...4000.0
        case .treble:
            return 4000.0...20000.0
        case .custom(let minHz, let maxHz):
            let lower = max(0.0, minHz)
            let upper = max(lower, maxHz)
            return lower...upper
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type, minHz, maxHz
    }

    private enum BandType: String, Codable {
        case bass, midrange, treble, custom
    }

    init(from decoder: Decoder) throws {
        if let singleString = try? decoder.singleValueContainer().decode(String.self) {
            switch singleString.lowercased() {
            case "bass": self = .bass
            case "midrange": self = .midrange
            case "treble": self = .treble
            default: self = .bass
            }
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = (try? container.decode(BandType.self, forKey: .type)) ?? .bass
        switch type {
        case .bass:
            self = .bass
        case .midrange:
            self = .midrange
        case .treble:
            self = .treble
        case .custom:
            let minHz = (try? container.decode(Double.self, forKey: .minHz)) ?? 20.0
            let maxHz = (try? container.decode(Double.self, forKey: .maxHz)) ?? 20000.0
            self = .custom(minHz: minHz, maxHz: maxHz)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .bass:
            try container.encode(BandType.bass, forKey: .type)
        case .midrange:
            try container.encode(BandType.midrange, forKey: .type)
        case .treble:
            try container.encode(BandType.treble, forKey: .type)
        case .custom(let minHz, let maxHz):
            try container.encode(BandType.custom, forKey: .type)
            try container.encode(minHz, forKey: .minHz)
            try container.encode(maxHz, forKey: .maxHz)
        }
    }
}

enum AudioReactiveTargetProperty: String, Codable, Sendable, CaseIterable {
    case scale
    case opacity
    case rotation
    case positionX
    case positionY
    case effectParam
}

struct AudioReactiveSpec: Codable, Sendable, Equatable, Identifiable {
    var id: String
    var frequencyBand: AudioReactiveFrequencyBand
    var targetProperty: AudioReactiveTargetProperty
    var targetEffectId: String?
    var targetEffectParamName: String?
    var minOutput: Double
    var maxOutput: Double
    var threshold: Double
    var attackMs: Double
    var releaseMs: Double
    var sourceAudioClipId: String
    var isActive: Bool

    init(
        id: String = UUID().uuidString,
        frequencyBand: AudioReactiveFrequencyBand = .bass,
        targetProperty: AudioReactiveTargetProperty = .scale,
        targetEffectId: String? = nil,
        targetEffectParamName: String? = nil,
        minOutput: Double = 0.0,
        maxOutput: Double = 1.0,
        threshold: Double = 0.1,
        attackMs: Double = 20.0,
        releaseMs: Double = 100.0,
        sourceAudioClipId: String,
        isActive: Bool = true
    ) {
        self.id = id
        self.frequencyBand = frequencyBand
        self.targetProperty = targetProperty
        self.targetEffectId = targetEffectId
        self.targetEffectParamName = targetEffectParamName
        self.minOutput = minOutput
        self.maxOutput = maxOutput
        self.threshold = threshold
        self.attackMs = attackMs
        self.releaseMs = releaseMs
        self.sourceAudioClipId = sourceAudioClipId
        self.isActive = isActive
    }

    private enum CodingKeys: String, CodingKey {
        case id, frequencyBand, targetProperty, targetEffectId, targetEffectParamName
        case minOutput, maxOutput, threshold, attackMs, releaseMs, sourceAudioClipId, isActive
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? container.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.frequencyBand = (try? container.decode(AudioReactiveFrequencyBand.self, forKey: .frequencyBand)) ?? .bass
        self.targetProperty = (try? container.decode(AudioReactiveTargetProperty.self, forKey: .targetProperty)) ?? .scale
        self.targetEffectId = try? container.decodeIfPresent(String.self, forKey: .targetEffectId)
        self.targetEffectParamName = try? container.decodeIfPresent(String.self, forKey: .targetEffectParamName)
        self.minOutput = (try? container.decode(Double.self, forKey: .minOutput)) ?? 0.0
        self.maxOutput = (try? container.decode(Double.self, forKey: .maxOutput)) ?? 1.0
        self.threshold = (try? container.decode(Double.self, forKey: .threshold)) ?? 0.1
        self.attackMs = (try? container.decode(Double.self, forKey: .attackMs)) ?? 20.0
        self.releaseMs = (try? container.decode(Double.self, forKey: .releaseMs)) ?? 100.0
        self.sourceAudioClipId = (try? container.decode(String.self, forKey: .sourceAudioClipId)) ?? ""
        self.isActive = (try? container.decode(Bool.self, forKey: .isActive)) ?? true
    }
}
