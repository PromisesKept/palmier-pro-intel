import Foundation

struct WordTiming: Codable, Sendable, Equatable, Hashable {
    var text: String
    var startFrame: Int
    var endFrame: Int
}

struct TextAnimation: Codable, Sendable, Equatable {
    var preset: Preset = .none
    var perWordFrames: Int = 6
    var highlight: TextStyle.RGBA?
    var pathId: String?
    var letterSpacing: Double = 0.0
    var lineSpacing: Double = 0.0
    var characterOffset: Int = 0
    var perCharacterRandom: Bool = false

    // Warp
    var warp: TextWarpSpec?

    // Per-letter 3D
    var letterRotationX: Double = 0.0    // degrees tilt per character (default 0)
    var letterRotationY: Double = 0.0    // degrees pan per character (default 0)
    var letterPerspective: Double = 0.0  // 0...1 perspective amount (default 0)

    // Baseline
    var baselineShift: Double = 0.0      // pt offset from baseline (default 0)
    var baselineWave: Double = 0.0       // amplitude of sine wave baseline (default 0)
    var baselineWaveFrequency: Double = 1.0  // Hz of baseline wave (default 1)

    // Variable font
    var variableFontWeight: Double?    // 100...900, overrides font weight
    var variableFontWidth: Double?     // 75...125 (condensed...expanded)
    var variableFontWeightEnd: Double? // if set, animates weight from variableFontWeight to this

    // Layout
    var isRTL: Bool = false               // right-to-left layout (default false)
    var paragraphSpacing: Double = 0.0  // extra pt between paragraphs (default 0)
    var textBoxWidth: Double?     // explicit wrap width in normalized canvas units
    var textBoxHeight: Double?    // explicit box height (clips overflow)

    enum Preset: String, Codable, CaseIterable, Sendable {
        case none
        // Whole-clip / per-line.
        case fadeIn, popIn, slideUp, typewriter, elasticBounce
        // Per word.
        case wordReveal, wordSlide, wordPop, wordCycle, wordElastic, highlightPop, highlightBlock
        // Advanced Kinetic Character Animator
        case characterAnimator, characterWarp, textPathCurve, characterRandomizer
        // New presets
        case textWarp, baselineWave, variableFontPulse, perspectiveReveal, kinetic3D

        enum RenderMode { case entrance, perWord, typewriter, character }

        var renderMode: RenderMode {
            switch self {
            case .none, .fadeIn, .popIn, .slideUp, .elasticBounce: return .entrance
            case .typewriter: return .typewriter
            case .wordReveal, .wordSlide, .wordPop, .wordCycle, .wordElastic,
                 .highlightPop, .highlightBlock: return .perWord
            case .characterAnimator, .characterWarp, .textPathCurve, .characterRandomizer,
                 .textWarp, .baselineWave, .variableFontPulse, .perspectiveReveal, .kinetic3D: return .character
            }
        }

        var isPerWord: Bool { renderMode == .perWord }
        var usesHighlight: Bool { isPerWord }

        var displayName: String {
            switch self {
            case .none: return L10n.key("Off")
            case .fadeIn: return L10n.key("Fade In")
            case .popIn: return L10n.key("Pop In")
            case .slideUp: return L10n.key("Slide Up")
            case .typewriter: return L10n.key("Typewriter")
            case .elasticBounce: return L10n.key("Elastic Spring")
            case .wordReveal: return L10n.key("Word Reveal")
            case .wordSlide: return L10n.key("Word Slide")
            case .wordPop: return L10n.key("Word Pop")
            case .wordCycle: return L10n.key("Word Cycle")
            case .wordElastic: return L10n.key("Word Elastic")
            case .highlightPop: return L10n.key("Highlight")
            case .highlightBlock: return L10n.key("Highlight Block")
            case .characterAnimator: return L10n.key("Character Animator")
            case .characterWarp: return L10n.key("Character Warp")
            case .textPathCurve: return L10n.key("Text-on-Path")
            case .characterRandomizer: return L10n.key("Character Randomizer")
            case .textWarp: return L10n.key("Text Warp")
            case .baselineWave: return L10n.key("Baseline Wave")
            case .variableFontPulse: return L10n.key("Variable Font Pulse")
            case .perspectiveReveal: return L10n.key("Perspective Reveal")
            case .kinetic3D: return L10n.key("Kinetic 3D")
            }
        }

        static let agentValues: [String] = ["off"] + allCases.filter { $0 != .none }.map(\.rawValue)

        static let perLine: [Preset] = [.fadeIn, .popIn, .slideUp, .typewriter, .elasticBounce]
        static let perWord: [Preset] = [.wordReveal, .wordSlide, .wordPop, .wordCycle, .wordElastic,
                                        .highlightPop, .highlightBlock]
    }

    var isActive: Bool { preset != .none }

    static let defaultHighlight = TextStyle.RGBA(r: 1, g: 0.85, b: 0, a: 1)

    private enum CodingKeys: String, CodingKey {
        case preset, perWordFrames, highlight, pathId, letterSpacing, lineSpacing, characterOffset, perCharacterRandom
        case warp, letterRotationX, letterRotationY, letterPerspective, baselineShift, baselineWave, baselineWaveFrequency
        case variableFontWeight, variableFontWidth, variableFontWeightEnd, isRTL, paragraphSpacing, textBoxWidth, textBoxHeight
    }

    init(
        preset: Preset = .none,
        perWordFrames: Int = 6,
        highlight: TextStyle.RGBA? = nil,
        pathId: String? = nil,
        letterSpacing: Double = 0.0,
        lineSpacing: Double = 0.0,
        characterOffset: Int = 0,
        perCharacterRandom: Bool = false,
        warp: TextWarpSpec? = nil,
        letterRotationX: Double = 0.0,
        letterRotationY: Double = 0.0,
        letterPerspective: Double = 0.0,
        baselineShift: Double = 0.0,
        baselineWave: Double = 0.0,
        baselineWaveFrequency: Double = 1.0,
        variableFontWeight: Double? = nil,
        variableFontWidth: Double? = nil,
        variableFontWeightEnd: Double? = nil,
        isRTL: Bool = false,
        paragraphSpacing: Double = 0.0,
        textBoxWidth: Double? = nil,
        textBoxHeight: Double? = nil
    ) {
        self.preset = preset
        self.perWordFrames = perWordFrames
        self.highlight = highlight
        self.pathId = pathId
        self.letterSpacing = letterSpacing
        self.lineSpacing = lineSpacing
        self.characterOffset = characterOffset
        self.perCharacterRandom = perCharacterRandom
        self.warp = warp
        self.letterRotationX = letterRotationX
        self.letterRotationY = letterRotationY
        self.letterPerspective = letterPerspective
        self.baselineShift = baselineShift
        self.baselineWave = baselineWave
        self.baselineWaveFrequency = baselineWaveFrequency
        self.variableFontWeight = variableFontWeight
        self.variableFontWidth = variableFontWidth
        self.variableFontWeightEnd = variableFontWeightEnd
        self.isRTL = isRTL
        self.paragraphSpacing = paragraphSpacing
        self.textBoxWidth = textBoxWidth
        self.textBoxHeight = textBoxHeight
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            preset: (try? c.decode(Preset.self, forKey: .preset)) ?? .none,
            perWordFrames: (try? c.decode(Int.self, forKey: .perWordFrames)) ?? 6,
            highlight: try? c.decode(TextStyle.RGBA.self, forKey: .highlight),
            pathId: try? c.decode(String.self, forKey: .pathId),
            letterSpacing: (try? c.decode(Double.self, forKey: .letterSpacing)) ?? 0.0,
            lineSpacing: (try? c.decode(Double.self, forKey: .lineSpacing)) ?? 0.0,
            characterOffset: (try? c.decode(Int.self, forKey: .characterOffset)) ?? 0,
            perCharacterRandom: (try? c.decode(Bool.self, forKey: .perCharacterRandom)) ?? false,
            warp: try? c.decode(TextWarpSpec.self, forKey: .warp),
            letterRotationX: (try? c.decode(Double.self, forKey: .letterRotationX)) ?? 0.0,
            letterRotationY: (try? c.decode(Double.self, forKey: .letterRotationY)) ?? 0.0,
            letterPerspective: (try? c.decode(Double.self, forKey: .letterPerspective)) ?? 0.0,
            baselineShift: (try? c.decode(Double.self, forKey: .baselineShift)) ?? 0.0,
            baselineWave: (try? c.decode(Double.self, forKey: .baselineWave)) ?? 0.0,
            baselineWaveFrequency: (try? c.decode(Double.self, forKey: .baselineWaveFrequency)) ?? 1.0,
            variableFontWeight: try? c.decode(Double.self, forKey: .variableFontWeight),
            variableFontWidth: try? c.decode(Double.self, forKey: .variableFontWidth),
            variableFontWeightEnd: try? c.decode(Double.self, forKey: .variableFontWeightEnd),
            isRTL: (try? c.decode(Bool.self, forKey: .isRTL)) ?? false,
            paragraphSpacing: (try? c.decode(Double.self, forKey: .paragraphSpacing)) ?? 0.0,
            textBoxWidth: try? c.decode(Double.self, forKey: .textBoxWidth),
            textBoxHeight: try? c.decode(Double.self, forKey: .textBoxHeight)
        )
    }
}
