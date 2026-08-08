import Foundation

extension ToolExecutor {
    func setTextAnimation(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("set_text_animation: missing clipId")
        }

        let presetRaw = args["preset"] as? String ?? "characterAnimator"
        let preset = TextAnimation.Preset(rawValue: presetRaw) ?? .characterAnimator
        let letterSpacing = (args["letterSpacing"] as? NSNumber)?.doubleValue ?? 0.0
        let lineSpacing = (args["lineSpacing"] as? NSNumber)?.doubleValue ?? 0.0
        let perCharacterRandom = (args["perCharacterRandom"] as? Bool) ?? false
        let pathId = args["pathId"] as? String

        let textAnim = TextAnimation(
            preset: preset,
            perWordFrames: 6,
            highlight: nil,
            pathId: pathId,
            letterSpacing: letterSpacing,
            lineSpacing: lineSpacing,
            characterOffset: 0,
            perCharacterRandom: perCharacterRandom
        )

        editor.undo.perform("Set Text Animation") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].textAnimation = textAnim
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully applied Advanced Text Animation (\(preset.rawValue), letterSpacing=\(letterSpacing), lineSpacing=\(lineSpacing), random=\(perCharacterRandom)) to clip '\(clipId)'."
    }
}
