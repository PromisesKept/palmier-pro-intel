import CoreGraphics
import Foundation

extension ToolExecutor {
    func addDeformer(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String else {
            throw ToolError("add_deformer: missing clipId")
        }
        guard let deformerTypeRaw = args["deformerType"] as? String,
              let deformerType = DeformerType(rawValue: deformerTypeRaw) else {
            throw ToolError("add_deformer: missing or invalid deformerType. Must be one of: puppetPin, meshWarp, bezierWarp, bend, twist, springJoint")
        }

        let enabled = (args["enabled"] as? Bool) ?? true
        let amount = (args["amount"] as? NSNumber)?.doubleValue ?? 0.0

        var axis = CGPoint(x: 0.5, y: 0.5)
        if let axisArr = args["axis"] as? [NSNumber], axisArr.count >= 2 {
            axis = CGPoint(x: axisArr[0].doubleValue, y: axisArr[1].doubleValue)
        } else if let axisArr = args["axis"] as? [Double], axisArr.count >= 2 {
            axis = CGPoint(x: axisArr[0], y: axisArr[1])
        }

        var pins: [PuppetPin] = []
        if let pinDicts = args["puppetPins"] as? [[String: Any]] {
            for dict in pinDicts {
                let pinId = dict["id"] as? String ?? UUID().uuidString
                let orig = parsePoint(dict["originalPosition"]) ?? .zero
                let curr = parsePoint(dict["currentPosition"]) ?? orig
                let stiffness = (dict["stiffness"] as? NSNumber)?.doubleValue ?? 1.0
                let isFixed = (dict["isFixed"] as? Bool) ?? false
                pins.append(PuppetPin(id: pinId, originalPosition: orig, currentPosition: curr, stiffness: stiffness, isFixed: isFixed))
            }
        }

        var meshGrid: MeshWarpGrid?
        if let gridDict = args["meshGrid"] as? [String: Any] {
            let cols = (gridDict["cols"] as? NSNumber)?.intValue ?? 4
            let rows = (gridDict["rows"] as? NSNumber)?.intValue ?? 4
            var displacements: [CGPoint] = []
            if let dispArray = gridDict["displacements"] as? [Any] {
                for item in dispArray {
                    if let pt = parsePoint(item) {
                        displacements.append(pt)
                    }
                }
            }
            meshGrid = MeshWarpGrid(cols: cols, rows: rows, displacements: displacements)
        }

        var bezierCorners: [CGPoint] = []
        if let cornersArray = args["bezierCorners"] as? [Any] {
            for item in cornersArray {
                if let pt = parsePoint(item) {
                    bezierCorners.append(pt)
                }
            }
        }

        let springPinAId = args["springPinAId"] as? String
        let springPinBId = args["springPinBId"] as? String
        let springRestLength = (args["springRestLength"] as? NSNumber)?.doubleValue ?? 0.0
        let springStiffness = (args["springStiffness"] as? NSNumber)?.doubleValue ?? 0.0
        let springDamping = (args["springDamping"] as? NSNumber)?.doubleValue ?? 0.0

        let deformerId = UUID().uuidString
        let spec = DeformerSpec(
            id: deformerId,
            type: deformerType,
            enabled: enabled,
            puppetPins: pins,
            meshGrid: meshGrid,
            bezierCorners: bezierCorners,
            amount: amount,
            axis: axis,
            springPinAId: springPinAId,
            springPinBId: springPinBId,
            springRestLength: springRestLength,
            springStiffness: springStiffness,
            springDamping: springDamping
        )

        editor.undo.perform("Add Deformer") {
            if let loc = editor.findClip(id: clipId) {
                if editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].deformers == nil {
                    editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].deformers = []
                }
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].deformers?.append(spec)
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added \(deformerTypeRaw) deformer '\(deformerId)' to clip '\(clipId)'."
    }

    private func parsePoint(_ value: Any?) -> CGPoint? {
        guard let value else { return nil }
        if let arr = value as? [NSNumber], arr.count >= 2 {
            return CGPoint(x: arr[0].doubleValue, y: arr[1].doubleValue)
        }
        if let arr = value as? [Double], arr.count >= 2 {
            return CGPoint(x: arr[0], y: arr[1])
        }
        if let dict = value as? [String: Any],
           let xNum = (dict["x"] as? NSNumber)?.doubleValue,
           let yNum = (dict["y"] as? NSNumber)?.doubleValue {
            return CGPoint(x: xNum, y: yNum)
        }
        return nil
    }
}
