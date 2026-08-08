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

    enum Preset: String, Codable, CaseIterable, Sendable {
        case none
        // Whole-clip / per-line.
        case fadeIn, popIn, slideUp, typewriter, elasticBounce
        // Per word.
        case wordReveal, wordSlide, wordPop, wordCycle, wordElastic, highlightPop, highlightBlock
        // Advanced Kinetic Character Animator
        case characterAnimator, characterWarp, textPathCurve, characterRandomizer

        enum RenderMode { case entrance, perWord, typewriter, character }

        var renderMode: RenderMode {
            switch self {
            case .none, .fadeIn, .popIn, .slideUp, .elasticBounce: .entrance
            case .typewriter: .typewriter
            case .wordReveal, .wordSlide, .wordPop, .wordCycle, .wordElastic,
                 .highlightPop, .highlightBlock: .perWord
            case .characterAnimator, .characterWarp, .textPathCurve, .characterRandomizer: .character
            }
        }

        var isPerWord: Bool { renderMode == .perWord }
        var usesHighlight: Bool { isPerWord }

        var displayName: String {
            switch self {
            case .none: L10n.key("Off")
            case .fadeIn: L10n.key("Fade In")
            case .popIn: L10n.key("Pop In")
            case .slideUp: L10n.key("Slide Up")
            case .typewriter: L10n.key("Typewriter")
            case .elasticBounce: L10n.key("Elastic Spring")
            case .wordReveal: L10n.key("Word Reveal")
            case .wordSlide: L10n.key("Word Slide")
            case .wordPop: L10n.key("Word Pop")
            case .wordCycle: L10n.key("Word Cycle")
            case .wordElastic: L10n.key("Word Elastic")
            case .highlightPop: L10n.key("Highlight")
            case .highlightBlock: L10n.key("Highlight Block")
            case .characterAnimator: L10n.key("Character Animator")
            case .characterWarp: L10n.key("Character Warp")
            case .textPathCurve: L10n.key("Text-on-Path")
            case .characterRandomizer: L10n.key("Character Randomizer")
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
    }

    init(
        preset: Preset = .none,
        perWordFrames: Int = 6,
        highlight: TextStyle.RGBA? = nil,
        pathId: String? = nil,
        letterSpacing: Double = 0.0,
        lineSpacing: Double = 0.0,
        characterOffset: Int = 0,
        perCharacterRandom: Bool = false
    ) {
        self.preset = preset
        self.perWordFrames = perWordFrames
        self.highlight = highlight
        self.pathId = pathId
        self.letterSpacing = letterSpacing
        self.lineSpacing = lineSpacing
        self.characterOffset = characterOffset
        self.perCharacterRandom = perCharacterRandom
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            preset: (try? c.decode(Preset.self, forKey: .preset)) ?? .none,
            perWordFrames: (try? c.decode(Int.self, forKey: .perWordFrames)) ?? 6,
            highlight: try? c.decode(TextStyle.RGBA.self, forKey: .highlight)
        )
    }
}
