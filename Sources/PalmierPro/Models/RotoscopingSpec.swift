import Foundation

public enum RotoMode: String, Codable, Sendable, CaseIterable {
    case personSegmentation
    case foregroundObject
    case smartBezier
    case objectSaliency
    case humanBody
}

public struct RotoBrushCorrection: Codable, Sendable, Equatable {
    public var frame: Int
    public var isAdd: Bool
    public var points: [CGPoint]
    public var radius: Double

    public init(frame: Int, isAdd: Bool, points: [CGPoint], radius: Double) {
        self.frame = frame
        self.isAdd = isAdd
        self.points = points
        self.radius = radius
    }
}

public struct RotoscopingSpec: Codable, Sendable, Equatable {
    public var isEnabled: Bool
    public var mode: RotoMode
    public var edgeSoftness: Double   // Edge refinement softness (px)
    public var erosionDilation: Double // Edge erosion / expansion (px)
    public var isInverted: Bool
    public var trackedMotionId: String? // Linked motion tracking ID

    // Object segmentation
    public var subjectLabel: String?
    public var useObjectSaliency: Bool

    // Temporal consistency
    public var temporalConsistency: Bool
    public var temporalBlend: Double

    // Edge matting
    public var hairRefinement: Bool
    public var mattingRadius: Double

    // Manual brush corrections (stored as frame-indexed override masks)
    public var brushCorrections: [RotoBrushCorrection]

    public init(
        isEnabled: Bool = true,
        mode: RotoMode = .personSegmentation,
        edgeSoftness: Double = 2.0,
        erosionDilation: Double = 0.0,
        isInverted: Bool = false,
        trackedMotionId: String? = nil,
        subjectLabel: String? = nil,
        useObjectSaliency: Bool = false,
        temporalConsistency: Bool = false,
        temporalBlend: Double = 0.3,
        hairRefinement: Bool = false,
        mattingRadius: Double = 4.0,
        brushCorrections: [RotoBrushCorrection] = []
    ) {
        self.isEnabled = isEnabled
        self.mode = mode
        self.edgeSoftness = edgeSoftness
        self.erosionDilation = erosionDilation
        self.isInverted = isInverted
        self.trackedMotionId = trackedMotionId
        self.subjectLabel = subjectLabel
        self.useObjectSaliency = useObjectSaliency
        self.temporalConsistency = temporalConsistency
        self.temporalBlend = temporalBlend
        self.hairRefinement = hairRefinement
        self.mattingRadius = mattingRadius
        self.brushCorrections = brushCorrections
    }

    enum CodingKeys: String, CodingKey {
        case isEnabled, mode, edgeSoftness, erosionDilation, isInverted, trackedMotionId
        case subjectLabel, useObjectSaliency, temporalConsistency, temporalBlend
        case hairRefinement, mattingRadius, brushCorrections
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isEnabled = (try? container.decodeIfPresent(Bool.self, forKey: .isEnabled)) ?? true
        self.mode = (try? container.decodeIfPresent(RotoMode.self, forKey: .mode)) ?? .personSegmentation
        self.edgeSoftness = (try? container.decodeIfPresent(Double.self, forKey: .edgeSoftness)) ?? 2.0
        self.erosionDilation = (try? container.decodeIfPresent(Double.self, forKey: .erosionDilation)) ?? 0.0
        self.isInverted = (try? container.decodeIfPresent(Bool.self, forKey: .isInverted)) ?? false
        self.trackedMotionId = try? container.decodeIfPresent(String.self, forKey: .trackedMotionId)
        
        self.subjectLabel = try? container.decodeIfPresent(String.self, forKey: .subjectLabel)
        self.useObjectSaliency = (try? container.decodeIfPresent(Bool.self, forKey: .useObjectSaliency)) ?? false
        self.temporalConsistency = (try? container.decodeIfPresent(Bool.self, forKey: .temporalConsistency)) ?? false
        self.temporalBlend = (try? container.decodeIfPresent(Double.self, forKey: .temporalBlend)) ?? 0.3
        self.hairRefinement = (try? container.decodeIfPresent(Bool.self, forKey: .hairRefinement)) ?? false
        self.mattingRadius = (try? container.decodeIfPresent(Double.self, forKey: .mattingRadius)) ?? 4.0
        self.brushCorrections = (try? container.decodeIfPresent([RotoBrushCorrection].self, forKey: .brushCorrections)) ?? []
    }
}
