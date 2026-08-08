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

        // Warp
        let warpStyleStr = args["warp_style"] as? String
        var warp: TextWarpSpec?
        if let warpStyleStr, let style = TextWarpStyle(rawValue: warpStyleStr) {
            warp = TextWarpSpec(
                style: style,
                bend: (args["warp_bend"] as? NSNumber)?.doubleValue ?? 0.0,
                horizontalDistort: (args["warp_h_distort"] as? NSNumber)?.doubleValue ?? 0.0,
                verticalDistort: (args["warp_v_distort"] as? NSNumber)?.doubleValue ?? 0.0
            )
        }

        let letterRotationX = (args["letter_rotation_x"] as? NSNumber)?.doubleValue ?? 0.0
        let letterRotationY = (args["letter_rotation_y"] as? NSNumber)?.doubleValue ?? 0.0
        let letterPerspective = (args["letter_perspective"] as? NSNumber)?.doubleValue ?? 0.0

        let baselineShift = (args["baseline_shift"] as? NSNumber)?.doubleValue ?? 0.0
        let baselineWave = (args["baseline_wave"] as? NSNumber)?.doubleValue ?? 0.0

        let variableFontWeight = (args["variable_font_weight"] as? NSNumber)?.doubleValue
        let variableFontWeightEnd = (args["variable_font_weight_end"] as? NSNumber)?.doubleValue
        let variableFontWidth = (args["variable_font_width"] as? NSNumber)?.doubleValue

        let isRTL = (args["is_rtl"] as? Bool) ?? false
        let textBoxWidth = (args["text_box_width"] as? NSNumber)?.doubleValue
        let textBoxHeight = (args["text_box_height"] as? NSNumber)?.doubleValue

        let textAnim = TextAnimation(
            preset: preset,
            perWordFrames: 6,
            highlight: nil,
            pathId: pathId,
            letterSpacing: letterSpacing,
            lineSpacing: lineSpacing,
            characterOffset: 0,
            perCharacterRandom: perCharacterRandom,
            warp: warp,
            letterRotationX: letterRotationX,
            letterRotationY: letterRotationY,
            letterPerspective: letterPerspective,
            baselineShift: baselineShift,
            baselineWave: baselineWave,
            variableFontWeight: variableFontWeight,
            variableFontWidth: variableFontWidth,
            variableFontWeightEnd: variableFontWeightEnd,
            isRTL: isRTL,
            textBoxWidth: textBoxWidth,
            textBoxHeight: textBoxHeight
        )

        editor.undo.perform("Set Text Animation") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].textAnimation = textAnim
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully applied Advanced Text Animation (\(preset.rawValue)) to clip '\(clipId)'."
    }
}
