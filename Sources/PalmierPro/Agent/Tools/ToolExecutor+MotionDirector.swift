import Foundation

extension ToolExecutor {
    func motionDirector(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = (args["clip_id"] as? String) ?? (args["clipId"] as? String) else {
            throw ToolError("motion_director: missing clip_id")
        }

        guard let description = (args["description"] as? String), !description.isEmpty else {
            throw ToolError("motion_director: missing description")
        }

        let previewOnly = (args["preview_only"] as? Bool) ?? (args["previewOnly"] as? Bool) ?? false

        guard let loc = editor.findClip(id: clipId) else {
            throw ToolError("motion_director: Clip '\(clipId)' not found.")
        }

        let clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
        let fps = editor.timeline.fps

        let intent = MotionDirectorEngine.parseIntent(description)
        let plan = MotionDirectorEngine.generatePlan(intent: intent, clip: clip, fps: fps)

        if !previewOnly {
            editor.undo.perform("AI Motion Director") {
                if let l = editor.findClip(id: clipId) {
                    var updatedClip = editor.timeline.tracks[l.trackIndex].clips[l.clipIndex]
                    MotionDirectorEngine.applyPlan(plan, to: &updatedClip)
                    editor.timeline.tracks[l.trackIndex].clips[l.clipIndex] = updatedClip
                }
            }
            editor.notifyTimelineChanged()
        }

        let resultObj: [String: Any] = [
            "clipId": clipId,
            "status": previewOnly ? "preview" : "applied",
            "description": description,
            "motionPlan": [
                "summary": plan.description,
                "positionKeyframesCount": plan.positionKeyframes.count,
                "scaleKeyframesCount": plan.scaleKeyframes.count,
                "rotationKeyframesCount": plan.rotationKeyframes.count,
                "opacityKeyframesCount": plan.opacityKeyframes.count,
                "motionBlurEnabled": plan.motionBlurEnabled,
                "effectsAppliedCount": plan.effectsToApply.count
            ],
            "keyframes": [
                "position": plan.positionKeyframes.map { ["frame": $0.frame, "x": $0.x, "y": $0.y, "easing": $0.easing] },
                "scale": plan.scaleKeyframes.map { ["frame": $0.frame, "width": $0.width, "height": $0.height, "easing": $0.easing] },
                "rotation": plan.rotationKeyframes.map { ["frame": $0.frame, "degrees": $0.degrees, "easing": $0.easing] },
                "opacity": plan.opacityKeyframes.map { ["frame": $0.frame, "opacity": $0.opacity, "easing": $0.easing] }
            ]
        ]

        if let jsonString = Self.jsonString(resultObj) {
            return jsonString
        }

        let actionStr = previewOnly ? "Generated motion plan preview" : "Applied AI motion plan"
        return "\(actionStr) for clip '\(clipId)': \(plan.description)"
    }
}
