import Foundation

extension ToolExecutor {
    func applyRotoscoping(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("apply_rotoscoping: missing clipId")
        }

        let modeRaw = args["mode"] as? String ?? "personSegmentation"
        let mode = RotoMode(rawValue: modeRaw) ?? .personSegmentation
        let edgeSoftness = (args["edgeSoftness"] as? NSNumber)?.doubleValue ?? 2.0
        let erosionDilation = (args["erosionDilation"] as? NSNumber)?.doubleValue ?? 0.0
        let isInverted = (args["isInverted"] as? Bool) ?? false
        let trackedMotionId = args["trackedMotionId"] as? String

        let subjectLabel = args["subject_label"] as? String
        let temporalConsistency = (args["temporal_consistency"] as? Bool) ?? false
        let temporalBlend = (args["temporal_blend"] as? NSNumber)?.doubleValue ?? 0.3
        let hairRefinement = (args["hair_refinement"] as? Bool) ?? false
        let useObjectSaliency = (mode == .objectSaliency || mode == .foregroundObject)

        let spec = RotoscopingSpec(
            isEnabled: true,
            mode: mode,
            edgeSoftness: edgeSoftness,
            erosionDilation: erosionDilation,
            isInverted: isInverted,
            trackedMotionId: trackedMotionId,
            subjectLabel: subjectLabel,
            useObjectSaliency: useObjectSaliency,
            temporalConsistency: temporalConsistency,
            temporalBlend: temporalBlend,
            hairRefinement: hairRefinement,
            mattingRadius: 4.0,
            brushCorrections: []
        )

        editor.undo.perform("Apply AI Rotoscoping") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].rotoscoping = spec
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully applied AI Rotoscoping (\(mode.rawValue), softness=\(edgeSoftness)px, inverted=\(isInverted), temporal=\(temporalConsistency), hair=\(hairRefinement)) to clip '\(clipId)'."
    }
}
