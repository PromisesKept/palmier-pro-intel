import Foundation
import CoreGraphics

extension ToolExecutor {
    func addMask(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("add_mask: missing clipId")
        }

        let blendModeRaw = args["blendMode"] as? String ?? "add"
        let blendMode = MaskBlendMode(rawValue: blendModeRaw) ?? .add
        let feather = (args["feather"] as? NSNumber)?.doubleValue ?? 0.0
        let expansion = (args["expansion"] as? NSNumber)?.doubleValue ?? 0.0
        let isInverted = (args["isInverted"] as? Bool) ?? false

        let maskId = UUID().uuidString
        let mask = VectorMask(
            id: maskId,
            isEnabled: true,
            blendMode: blendMode,
            feather: feather,
            expansion: expansion,
            isInverted: isInverted,
            points: [
                BezierControlPoint(point: CGPoint(x: 0.1, y: 0.1)),
                BezierControlPoint(point: CGPoint(x: 0.9, y: 0.1)),
                BezierControlPoint(point: CGPoint(x: 0.9, y: 0.9)),
                BezierControlPoint(point: CGPoint(x: 0.1, y: 0.9))
            ]
        )

        editor.undo.perform("Add Vector Mask") {
            if let loc = editor.findClip(id: clipId) {
                if editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].vectorMasks == nil {
                    editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].vectorMasks = []
                }
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].vectorMasks?.append(mask)
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added Vector Mask '\(maskId)' (mode=\(blendMode.rawValue), feather=\(feather)px, expansion=\(expansion)px) to clip '\(clipId)'."
    }

    func applyTrackMatte(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clip_id"] as? String else {
            throw ToolError("apply_track_matte: missing clip_id")
        }
        guard let matteId = args["matte_clip_id"] as? String else {
            throw ToolError("apply_track_matte: missing matte_clip_id")
        }
        guard let modeStr = args["mode"] as? String, let mode = TrackMatteMode(rawValue: modeStr) else {
            throw ToolError("apply_track_matte: missing or invalid mode. Must be one of: alpha, luma, invertedAlpha, invertedLuma")
        }
        
        guard let _ = editor.findClip(id: matteId) else {
            throw ToolError("apply_track_matte: matte clip not found")
        }

        editor.undo.perform("Apply Track Matte") {
            if let loc = editor.findClip(id: clipId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].trackMatteId = matteId
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].trackMatteMode = mode
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully applied track matte '\(matteId)' to clip '\(clipId)' with mode '\(modeStr)'."
    }
}
