import Foundation
import CoreGraphics

extension ToolExecutor {
    func setParent(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let childId = args["childClipId"] as? String else {
            throw ToolError("set_parent: missing childClipId")
        }
        let parentId = args["parentClipId"] as? String

        editor.undo.perform("Set Parent Clip") {
            if let loc = editor.findClip(id: childId) {
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].parentId = parentId
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully set parent of '\(childId)' to '\(parentId ?? "none")'."
    }

    func addNullObject(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        let trackIndex = editor.timeline.tracks.firstIndex(where: { $0.type == .video }) ?? 0
        let nullId = UUID().uuidString
        let clip = Clip(
            id: nullId,
            mediaRef: "null_object",
            mediaType: .nullObject,
            startFrame: editor.activeFrame,
            durationFrames: 300
        )

        editor.undo.perform("Add Null Object") {
            editor.timeline.tracks[trackIndex].clips.append(clip)
        }
        editor.notifyTimelineChanged()

        return "Successfully created Null Object layer with ID '\(nullId)'."
    }

    func solveIK(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let bone1Id = args["bone1ClipId"] as? String,
              let bone2Id = args["bone2ClipId"] as? String else {
            throw ToolError("solve_ik: missing bone1ClipId or bone2ClipId")
        }
        let targetX = (args["targetX"] as? NSNumber)?.doubleValue ?? 100.0
        let targetY = (args["targetY"] as? NSNumber)?.doubleValue ?? 100.0
        let l1 = (args["length1"] as? NSNumber)?.doubleValue ?? 100.0
        let l2 = (args["length2"] as? NSNumber)?.doubleValue ?? 100.0

        let solution = InverseKinematics.solve2Bone(
            length1: l1,
            length2: l2,
            target: CGPoint(x: targetX, y: targetY)
        )

        editor.undo.perform("Solve IK") {
            if let loc1 = editor.findClip(id: bone1Id) {
                editor.timeline.tracks[loc1.trackIndex].clips[loc1.clipIndex].transform.rotation = solution.angle1Degrees
            }
            if let loc2 = editor.findClip(id: bone2Id) {
                editor.timeline.tracks[loc2.trackIndex].clips[loc2.clipIndex].transform.rotation = solution.angle2Degrees
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully solved 2-bone IK (bone1=\(String(format: "%.1f", solution.angle1Degrees))°, bone2=\(String(format: "%.1f", solution.angle2Degrees))°)."
    }
}
