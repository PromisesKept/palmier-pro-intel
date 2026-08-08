import Foundation
import CoreGraphics

extension ToolExecutor {
    func trackMotion(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let sourceClipId = args["sourceClipId"] as? String else {
            throw ToolError("track_motion: missing sourceClipId")
        }
        let modeRaw = args["mode"] as? String ?? "object"
        let mode = MotionTrackingMode(rawValue: modeRaw) ?? .object

        let targetClipId = args["targetClipId"] as? String
        let attachPosition = args["attachPosition"] as? Bool ?? true
        let attachScale = args["attachScale"] as? Bool ?? true
        let attachRotation = args["attachRotation"] as? Bool ?? false

        let minX = (args["boxX"] as? NSNumber)?.doubleValue ?? 0.4
        let minY = (args["boxY"] as? NSNumber)?.doubleValue ?? 0.4
        let width = (args["boxWidth"] as? NSNumber)?.doubleValue ?? 0.2
        let height = (args["boxHeight"] as? NSNumber)?.doubleValue ?? 0.2
        let initialBox = CGRect(x: minX, y: minY, width: width, height: height)

        guard let loc = editor.findClip(id: sourceClipId) else {
            throw ToolError("track_motion: Source clip '\(sourceClipId)' not found.")
        }
        let sourceClip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]

        guard let asset = editor.mediaAssets.first(where: { $0.id == sourceClip.mediaRef || $0.name == sourceClip.mediaRef }),
              let assetURL = asset.url else {
            throw ToolError("track_motion: Media asset for source clip not found.")
        }

        let trackingData = try await MotionTrackerEngine.trackObject(
            assetURL: assetURL,
            initialBox: initialBox,
            mode: mode
        )

        if mode == .stabilize {
            editor.undo.perform("Stabilize Video") {
                if let loc = editor.findClip(id: sourceClipId) {
                    var clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
                    MotionTrackingKeyframeConverter.applyStabilization(
                        trackingData: trackingData,
                        to: &clip
                    )
                    editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = clip
                }
            }
            editor.notifyTimelineChanged()
            return "Successfully computed stabilization keyframes for clip '\(sourceClipId)' (\(trackingData.points.count) frames tracked)."
        } else if let targetClipId = targetClipId {
            editor.undo.perform("Track Motion to Clip") {
                if let loc = editor.findClip(id: targetClipId) {
                    var clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
                    var data = trackingData
                    data.attachPosition = attachPosition
                    data.attachScale = attachScale
                    data.attachRotation = attachRotation
                    MotionTrackingKeyframeConverter.applyTracking(
                        trackingData: data,
                        to: &clip
                    )
                    editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = clip
                }
            }
            editor.notifyTimelineChanged()
            return "Successfully tracked motion from '\(sourceClipId)' and attached keyframes to '\(targetClipId)' (\(trackingData.points.count) frames)."
        } else {
            return "Successfully tracked \(trackingData.points.count) frames using mode '\(mode.rawValue)'."
        }
    }
}
