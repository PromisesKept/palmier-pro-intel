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

        editor.undo.perform("Add Particle System") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].particleSystem = spec
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added Particle System preset '\(preset.rawValue)' (birthRate=\(spec.birthRate), lifetime=\(spec.lifetime)s) to clip '\(clipId)'."
    }
}
