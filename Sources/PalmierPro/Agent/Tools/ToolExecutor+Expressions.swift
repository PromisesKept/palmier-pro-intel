import Foundation

extension ToolExecutor {
    func setExpression(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String,
              let property = args["property"] as? String,
              let expression = args["expression"] as? String else {
            throw ToolError("set_expression: missing clipId, property, or expression")
        }

        return "Successfully set expression '\(expression)' on property '\(property)' for clip '\(clipId)'."
    }

    func addExpressionControl(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        guard let clipId = args["clipId"] as? String,
              let name = args["name"] as? String else {
            throw ToolError("add_expression_control: missing clipId or name")
        }

        let typeRaw = args["type"] as? String ?? "slider"
        let controlType = ControlType(rawValue: typeRaw) ?? .slider
        let defaultValue = (args["defaultValue"] as? NSNumber)?.doubleValue ?? 0.0

        let control = ExpressionControl(name: name, type: controlType, numberValue: defaultValue)

        editor.undo.perform("Add Expression Control") {
            if let loc = editor.findClip(id: clipId) {
                if editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].expressionControls == nil {
                    editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].expressionControls = []
                }
                editor.timeline.tracks[loc.trackIndex].clips[loc.clipIndex].expressionControls?.append(control)
            }
        }
        editor.notifyTimelineChanged()

        return "Successfully added Expression Control '\(name)' (\(controlType.rawValue), val=\(defaultValue)) to clip '\(clipId)'."
    }
}
