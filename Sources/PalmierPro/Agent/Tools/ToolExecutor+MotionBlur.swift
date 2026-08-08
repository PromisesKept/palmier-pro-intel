import Foundation

extension ToolExecutor {
    func applyMotionBlur(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("apply_motion_blur: missing clipId")
        }

        let isEnabled = (args["isEnabled"] as? Bool) ?? true
        let shutterAngle = (args["shutterAngle"] as? NSNumber)?.doubleValue ?? 180.0
        let shutterPhase = (args["shutterPhase"] as? NSNumber)?.doubleValue ?? -90.0
        let isAdaptive = (args["isAdaptive"] as? Bool) ?? true
        let samples = (args["samples"] as? NSNumber)?.intValue ?? 16

        let spec = MotionBlurSpec(
            isEnabled: isEnabled,
            shutterAngle: shutterAngle,
            shutterPhase: shutterPhase,
            samples: samples,
            isAdaptive: isAdaptive
        )

        editor.undo.perform("Apply Motion Blur") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].motionBlur = spec
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully configured Motion Blur (enabled=\(isEnabled), shutterAngle=\(shutterAngle)°, shutterPhase=\(shutterPhase)°, adaptive=\(isAdaptive)) for clip '\(clipId)'."
    }
}
