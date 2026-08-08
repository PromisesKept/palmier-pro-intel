import Foundation

extension ToolExecutor {
    func addParticleSystem(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("add_particle_system: missing clipId")
        }

        let presetRaw = args["preset"] as? String ?? "sparks"
        let preset = ParticlePreset(rawValue: presetRaw) ?? .sparks
        var spec = ParticleEngine.specForPreset(preset)

        if let birthRate = (args["birthRate"] as? NSNumber)?.doubleValue { spec.birthRate = birthRate }
        if let lifetime = (args["lifetime"] as? NSNumber)?.doubleValue { spec.lifetime = lifetime }
        if let velocity = (args["velocity"] as? NSNumber)?.doubleValue { spec.velocity = velocity }
        if let is3d = args["is_3d"] as? Bool { spec.is3D = is3d }
        if let velocityZ = (args["velocity_z"] as? NSNumber)?.doubleValue { spec.velocityZ = velocityZ }
        if let gravityZ = (args["gravity_z"] as? NSNumber)?.doubleValue { spec.gravityZ = gravityZ }
        if let depthFade = args["depth_fade"] as? Bool { spec.depthFade = depthFade }
        if let trailEnabled = args["trail_enabled"] as? Bool { spec.trailEnabled = trailEnabled }
        if let trailLength = args["trail_length"] as? Int { spec.trailLength = trailLength }
        if let shapeStr = args["sprite_shape"] as? String, let shape = ParticleSpriteShape(rawValue: shapeStr) { spec.spriteShape = shape }
        if let rotationEnabled = args["rotation_enabled"] as? Bool { spec.rotationEnabled = rotationEnabled }
        if let respondToCamera = args["respond_to_camera"] as? Bool { spec.respondToCamera = respondToCamera }
        if let cameraParallaxScale = (args["camera_parallax_scale"] as? NSNumber)?.doubleValue { spec.cameraParallaxScale = cameraParallaxScale }


        editor.undo.perform("Add Particle System") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].particleSystem = spec
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added Particle System preset '\(preset.rawValue)' (birthRate=\(spec.birthRate), lifetime=\(spec.lifetime)s) to clip '\(clipId)'."
    }
}
