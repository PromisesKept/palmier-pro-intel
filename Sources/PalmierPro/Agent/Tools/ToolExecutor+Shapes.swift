import Foundation
import CoreGraphics

extension ToolExecutor {
    func addShape(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        let kindRaw = args["kind"] as? String ?? "rectangle"
        let kind = ShapeKind(rawValue: kindRaw) ?? .rectangle

        let fillTypeRaw = args["fillType"] as? String ?? "solid"
        let fillType = FillType(rawValue: fillTypeRaw) ?? .solid

        let strokeWidth = (args["strokeWidth"] as? NSNumber)?.doubleValue ?? 4.0
        let cornerRadius = (args["cornerRadius"] as? NSNumber)?.doubleValue ?? 0.0
        let pointsCount = (args["pointsCount"] as? NSNumber)?.intValue ?? 5

        let trimStart = (args["trimStart"] as? NSNumber)?.doubleValue ?? 0.0
        let trimEnd = (args["trimEnd"] as? NSNumber)?.doubleValue ?? 1.0

        let shape = ShapeLayer(
            kind: kind,
            pointsCount: pointsCount,
            cornerRadius: cornerRadius,
            strokeWidth: strokeWidth,
            fillType: fillType,
            trimPath: TrimPathSpec(start: trimStart, end: trimEnd)
        )

        let trackIndex = editor.timeline.tracks.firstIndex(where: { $0.type == .video }) ?? 0
        let clipId = UUID().uuidString
        var clip = Clip(
            id: clipId,
            mediaRef: "shape_\(kindRaw)",
            mediaType: .shape,
            startFrame: editor.activeFrame,
            durationFrames: 150
        )
        clip.shapeLayer = shape

        editor.undo.perform("Add Shape Layer") {
            editor.timeline.tracks[trackIndex].clips.append(clip)
        }
        editor.notifyTimelineChanged()

        return "Successfully added Shape Layer (\(kind.rawValue), fill=\(fillType.rawValue), strokeWidth=\(strokeWidth)) to timeline with ID '\(clipId)'."
    }
}
