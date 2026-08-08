import Foundation
import CoreGraphics

extension ToolExecutor {
    func animateShape(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("animate_shape: missing clipId")
        }

        let drawOnDuration = (args["drawOnDuration"] as? NSNumber)?.doubleValue
        let repeaterModeRaw = args["repeaterMode"] as? String
        let repeaterMode = repeaterModeRaw != nil ? RepeaterMode(rawValue: repeaterModeRaw!) : nil
        let repeaterCount = (args["repeaterCount"] as? NSNumber)?.intValue ?? 3

        editor.undo.perform("Animate Shape Layer") {
            if let loc = editor.findClip(id: clipId) {
                var clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
                
                if let duration = drawOnDuration {
                    let totalFrames = Int((duration * Double(editor.timeline.fps)).rounded())
                    var cropKeyframes: [Keyframe<Crop>] = []
                    for f in 0...totalFrames {
                        let progress = Double(f) / Double(totalFrames)
                        cropKeyframes.append(Keyframe(frame: f, value: Crop(right: 1.0 - progress)))
                    }
                    clip.cropTrack = KeyframeTrack(keyframes: cropKeyframes)
                }

                if let mode = repeaterMode {
                    var repeater = ShapeRepeater(count: repeaterCount, mode: mode)
                    if mode == .radial {
                        repeater.angleStep = 360.0 / Double(repeaterCount)
                    }
                }
                
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = clip
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added shape animation (drawOn=\(drawOnDuration ?? 0)s, repeater=\(repeaterModeRaw ?? "none")) to clip '\(clipId)'."
    }

    func addShapeModifier(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clip_id"] as? String,
              let modifierTypeStr = args["modifier_type"] as? String,
              let modifierType = ShapeModifierType(rawValue: modifierTypeStr) else {
            throw ToolError("add_shape_modifier: missing clip_id or invalid modifier_type")
        }

        let params = args["params"] as? [String: Double] ?? [:]
        let enabled = args["enabled"] as? Bool ?? true
        let index = args["index"] as? Int

        let modifier = ShapeModifier(type: modifierType, enabled: enabled, params: params)

        var found = false
        editor.undo.perform("Add Shape Modifier") {
            if let loc = editor.findClip(id: clipId) {
                var clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
                
                if clip.shapeLayer == nil {
                    // Create default shape layer if none
                    clip.shapeLayer = ShapeLayer()
                }
                
                if var shapeLayer = clip.shapeLayer {
                    if let idx = index, idx >= 0, idx <= shapeLayer.modifiers.count {
                        shapeLayer.modifiers.insert(modifier, at: idx)
                    } else {
                        shapeLayer.modifiers.append(modifier)
                    }
                    clip.shapeLayer = shapeLayer
                }
                
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = clip
                found = true
            }
        }
        
        if found {
            editor.notifyTimelineChanged()
            return "Successfully added shape modifier '\(modifierType.rawValue)' to clip '\(clipId)'."
        } else {
            throw ToolError("Clip '\(clipId)' not found.")
        }
    }
}
