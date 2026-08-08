import Foundation
import CoreGraphics

extension ToolExecutor {
    func setMotionPath(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("set_motion_path: missing clipId")
        }

        guard let pointsRaw = args["points"] as? [[String: Any]], pointsRaw.count >= 2 else {
            throw ToolError("set_motion_path: points must contain at least 2 control points [[x, y], ...]")
        }

        let autoOrient = args["autoOrient"] as? Bool ?? true
        let loopModeRaw = args["loopMode"] as? String ?? "once"
        let loopMode = MotionPathLoopMode(rawValue: loopModeRaw) ?? .once

        var controlPoints: [BezierControlPoint] = []
        for ptDict in pointsRaw {
            let x = (ptDict["x"] as? NSNumber)?.doubleValue ?? 0.0
            let y = (ptDict["y"] as? NSNumber)?.doubleValue ?? 0.0
            let inX = (ptDict["inX"] as? NSNumber)?.doubleValue ?? 0.0
            let inY = (ptDict["inY"] as? NSNumber)?.doubleValue ?? 0.0
            let outX = (ptDict["outX"] as? NSNumber)?.doubleValue ?? 0.0
            let outY = (ptDict["outY"] as? NSNumber)?.doubleValue ?? 0.0

            controlPoints.append(BezierControlPoint(
                point: CGPoint(x: x, y: y),
                inHandle: CGPoint(x: inX, y: inY),
                outHandle: CGPoint(x: outX, y: outY)
            ))
        }

        let motionPath = MotionPath(
            points: controlPoints,
            autoOrient: autoOrient,
            loopMode: loopMode
        )

        editor.undo.perform("Set Motion Path") {
            if let loc = editor.findClip(id: clipId) {
                var clip = editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex]
                MotionPathEvaluator.bakeToKeyframes(
                    path: motionPath,
                    clip: &clip
                )
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex] = clip
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully generated Bezier motion path keyframes for clip '\(clipId)' (\(controlPoints.count) points, autoOrient=\(autoOrient), loopMode=\(loopMode.rawValue))."
    }
}
