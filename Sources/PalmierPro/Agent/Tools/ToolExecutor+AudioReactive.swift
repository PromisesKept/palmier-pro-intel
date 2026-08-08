import Foundation

extension ToolExecutor {
    func bindAudioReactive(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> ToolResult {
        guard let targetClipId = args.string("targetClipId") ?? args.string("target_clip_id") else {
            throw ToolError("bind_audio_reactive: missing targetClipId")
        }
        guard let sourceAudioClipId = args.string("sourceAudioClipId") ?? args.string("source_audio_clip_id") else {
            throw ToolError("bind_audio_reactive: missing sourceAudioClipId")
        }
        guard let targetPropertyStr = args.string("targetProperty") ?? args.string("target_property"),
              let targetProperty = AudioReactiveTargetProperty(rawValue: targetPropertyStr) else {
            throw ToolError("bind_audio_reactive: missing or invalid targetProperty. Must be one of: scale, opacity, rotation, positionX, positionY, effectParam")
        }

        guard let targetLoc = editor.findClip(id: targetClipId) else {
            throw ToolError("Target clip not found: '\(targetClipId)'")
        }
        guard let sourceLoc = editor.findClip(id: sourceAudioClipId) else {
            throw ToolError("Source audio clip not found: '\(sourceAudioClipId)'")
        }

        let sourceClip = editor.timeline.tracks[sourceLoc.trackIndex].clips[sourceLoc.clipIndex]

        let bandStr = (args.string("frequencyBand") ?? args.string("frequency_band") ?? "bass").lowercased()
        let frequencyBand: AudioReactiveFrequencyBand
        switch bandStr {
        case "bass":
            frequencyBand = .bass
        case "midrange":
            frequencyBand = .midrange
        case "treble":
            frequencyBand = .treble
        case "custom":
            let minHz = (args["customMinHz"] as? NSNumber)?.doubleValue ?? (args["custom_min_hz"] as? NSNumber)?.doubleValue ?? 20.0
            let maxHz = (args["customMaxHz"] as? NSNumber)?.doubleValue ?? (args["custom_max_hz"] as? NSNumber)?.doubleValue ?? 20000.0
            frequencyBand = .custom(minHz: minHz, maxHz: maxHz)
        default:
            frequencyBand = .bass
        }

        let defaultMin: Double
        let defaultMax: Double
        switch targetProperty {
        case .scale:
            defaultMin = 1.0; defaultMax = 1.25
        case .opacity:
            defaultMin = 0.2; defaultMax = 1.0
        case .rotation:
            defaultMin = -10.0; defaultMax = 10.0
        case .positionX, .positionY:
            defaultMin = -50.0; defaultMax = 50.0
        case .effectParam:
            defaultMin = 0.0; defaultMax = 1.0
        }

        let minOutput = (args["minOutput"] as? NSNumber)?.doubleValue ?? (args["min_output"] as? NSNumber)?.doubleValue ?? defaultMin
        let maxOutput = (args["maxOutput"] as? NSNumber)?.doubleValue ?? (args["max_output"] as? NSNumber)?.doubleValue ?? defaultMax
        let threshold = (args["threshold"] as? NSNumber)?.doubleValue ?? 0.1
        let attackMs = (args["attackMs"] as? NSNumber)?.doubleValue ?? (args["attack_ms"] as? NSNumber)?.doubleValue ?? 20.0
        let releaseMs = (args["releaseMs"] as? NSNumber)?.doubleValue ?? (args["release_ms"] as? NSNumber)?.doubleValue ?? 100.0
        let targetEffectId = args.string("targetEffectId") ?? args.string("target_effect_id")
        let targetEffectParamName = args.string("targetEffectParamName") ?? args.string("target_effect_param_name")
        let isActive = (args["isActive"] as? Bool) ?? (args["is_active"] as? Bool) ?? true

        let spec = AudioReactiveSpec(
            frequencyBand: frequencyBand,
            targetProperty: targetProperty,
            targetEffectId: targetEffectId,
            targetEffectParamName: targetEffectParamName,
            minOutput: minOutput,
            maxOutput: maxOutput,
            threshold: threshold,
            attackMs: attackMs,
            releaseMs: releaseMs,
            sourceAudioClipId: sourceAudioClipId,
            isActive: isActive
        )

        let mediaAsset = editor.mediaAssets.first(where: { $0.id == sourceClip.mediaRef })
        let fps = editor.timeline.fps

        let snapshot = timelineSnapshot(editor)
        let actionName = "Bind Audio-Reactive Motion (\(targetPropertyStr))"

        let targetClip = editor.timeline.tracks[targetLoc.trackIndex].clips[targetLoc.clipIndex]
        let updatedClip = await Task.detached(priority: .userInitiated) {
            AudioAnalysisEngine.bake(
                targetClip: targetClip,
                sourceClip: sourceClip,
                mediaAsset: mediaAsset,
                spec: spec,
                fps: fps
            )
        }.value

        editor.undo.perform(actionName) {
            if let loc = editor.findClip(id: targetClipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = updatedClip
            }
        }

        return mutationResult(editor, since: snapshot, touched: [targetClipId])
    }
}
