import Foundation

public struct Camera3D: Codable, Sendable, Equatable, Identifiable {
    public var id: String = UUID().uuidString
    var name: String = "Camera 1"
    var isActive: Bool = true
    var position: SIMD3<Double> = SIMD3<Double>(0, 0, -1)
    var rotation: SIMD3<Double> = SIMD3<Double>(0, 0, 0)
    var fov: Double = 50
    var zoom: Double = 1
    var depthOfField: Bool = false
    var focusDistance: Double = 0.5
    var apertureSize: Double = 0.1
    var isShakeEnabled: Bool = false
    var shakeAmplitude: Double = 5
    var shakeFrequency: Double = 8

    var positionTrack: KeyframeTrack<AnimTriple>?
    var rotationTrack: KeyframeTrack<AnimTriple>?
    var fovTrack: KeyframeTrack<Double>?
    var zoomTrack: KeyframeTrack<Double>?
    
    private enum CodingKeys: String, CodingKey {
        case id, name, isActive, position, rotation, fov, zoom, depthOfField, focusDistance, apertureSize, isShakeEnabled, shakeAmplitude, shakeFrequency
        case positionTrack, rotationTrack, fovTrack, zoomTrack
    }
    
    init(
        id: String = UUID().uuidString,
        name: String = "Camera 1",
        isActive: Bool = true,
        position: SIMD3<Double> = SIMD3<Double>(0, 0, -1),
        rotation: SIMD3<Double> = SIMD3<Double>(0, 0, 0),
        fov: Double = 50,
        zoom: Double = 1,
        depthOfField: Bool = false,
        focusDistance: Double = 0.5,
        apertureSize: Double = 0.1,
        isShakeEnabled: Bool = false,
        shakeAmplitude: Double = 5,
        shakeFrequency: Double = 8,
        positionTrack: KeyframeTrack<AnimTriple>? = nil,
        rotationTrack: KeyframeTrack<AnimTriple>? = nil,
        fovTrack: KeyframeTrack<Double>? = nil,
        zoomTrack: KeyframeTrack<Double>? = nil
    ) {
        self.id = id
        self.name = name
        self.isActive = isActive
        self.position = position
        self.rotation = rotation
        self.fov = fov
        self.zoom = zoom
        self.depthOfField = depthOfField
        self.focusDistance = focusDistance
        self.apertureSize = apertureSize
        self.isShakeEnabled = isShakeEnabled
        self.shakeAmplitude = shakeAmplitude
        self.shakeFrequency = shakeFrequency
        self.positionTrack = positionTrack
        self.rotationTrack = rotationTrack
        self.fovTrack = fovTrack
        self.zoomTrack = zoomTrack
    }
    
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.name = (try? c.decode(String.self, forKey: .name)) ?? "Camera 1"
        self.isActive = (try? c.decode(Bool.self, forKey: .isActive)) ?? true
        self.position = (try? c.decode(SIMD3<Double>.self, forKey: .position)) ?? SIMD3<Double>(0, 0, -1)
        self.rotation = (try? c.decode(SIMD3<Double>.self, forKey: .rotation)) ?? SIMD3<Double>(0, 0, 0)
        self.fov = (try? c.decode(Double.self, forKey: .fov)) ?? 50
        self.zoom = (try? c.decode(Double.self, forKey: .zoom)) ?? 1
        self.depthOfField = (try? c.decode(Bool.self, forKey: .depthOfField)) ?? false
        self.focusDistance = (try? c.decode(Double.self, forKey: .focusDistance)) ?? 0.5
        self.apertureSize = (try? c.decode(Double.self, forKey: .apertureSize)) ?? 0.1
        self.isShakeEnabled = (try? c.decode(Bool.self, forKey: .isShakeEnabled)) ?? false
        self.shakeAmplitude = (try? c.decode(Double.self, forKey: .shakeAmplitude)) ?? 5
        self.shakeFrequency = (try? c.decode(Double.self, forKey: .shakeFrequency)) ?? 8
        self.positionTrack = try? c.decode(KeyframeTrack<AnimTriple>.self, forKey: .positionTrack)
        self.rotationTrack = try? c.decode(KeyframeTrack<AnimTriple>.self, forKey: .rotationTrack)
        self.fovTrack = try? c.decode(KeyframeTrack<Double>.self, forKey: .fovTrack)
        self.zoomTrack = try? c.decode(KeyframeTrack<Double>.self, forKey: .zoomTrack)
    }
}
