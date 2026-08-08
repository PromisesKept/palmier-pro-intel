import SwiftUI

struct Layer3DInspector: View {
    @Environment(EditorViewModel.self) var editor
    let selection: InspectorClipSelection

    private var clip: Clip? {
        selection.firstVisualClip
    }

    var body: some View {
        guard let clip = clip else { return AnyView(EmptyView()) }

        return AnyView(
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                EditorPanelGroup(L10n.key("3D Layer"), contentSpacing: AppTheme.Spacing.sm) {
                    Toggle(L10n.key("Enable 3D Layer"), isOn: Binding(
                        get: { clip.is3DLayer ?? false },
                        set: { val in
                            editor.commitClipProperties(clipIds: [clip.id]) { $0.is3DLayer = val }
                        }
                    ))
                    
                    if clip.is3DLayer == true {
                        HStack {
                            Text(L10n.key("Z Position"))
                            Spacer()
                            Slider(value: Binding(
                                get: { clip.positionZ ?? 0.0 },
                                set: { val in
                                    editor.commitClipProperties(clipIds: [clip.id]) { $0.positionZ = val }
                                }
                            ), in: -5...5, step: 0.01)
                            Text(String(format: "%.2f", clip.positionZ ?? 0.0))
                                .frame(width: 40)
                        }
                        
                        HStack {
                            Text(L10n.key("X Rotation"))
                            Spacer()
                            Slider(value: Binding(
                                get: { clip.rotationX ?? 0.0 },
                                set: { val in
                                    editor.commitClipProperties(clipIds: [clip.id]) { $0.rotationX = val }
                                }
                            ), in: -180...180, step: 1.0)
                            Text(String(format: "%.0f°", clip.rotationX ?? 0.0))
                                .frame(width: 40)
                        }
                        
                        HStack {
                            Text(L10n.key("Y Rotation"))
                            Spacer()
                            Slider(value: Binding(
                                get: { clip.rotationY ?? 0.0 },
                                set: { val in
                                    editor.commitClipProperties(clipIds: [clip.id]) { $0.rotationY = val }
                                }
                            ), in: -180...180, step: 1.0)
                            Text(String(format: "%.0f°", clip.rotationY ?? 0.0))
                                .frame(width: 40)
                        }
                    }
                }
                
                EditorPanelGroup(L10n.key("Matte"), contentSpacing: AppTheme.Spacing.sm) {
                    Picker(L10n.key("Track Matte Mode"), selection: Binding(
                        get: { clip.trackMatteMode ?? .alpha }, // default to .alpha if none to show picker option, wait, TrackMatteMode has no "None". The prompt says: "Track Matte Mode picker (None, Alpha, Luma, Inverted Alpha, Inverted Luma)".
                        // Wait, "None" is probably represented by nil? Yes.
                        // But SwiftUI Picker with nil can be tricky.
                        set: { val in
                            editor.commitClipProperties(clipIds: [clip.id]) { $0.trackMatteMode = val }
                        }
                    )) {
                        Text(L10n.key("None")).tag(TrackMatteMode?.none)
                        Text(L10n.key("Alpha")).tag(TrackMatteMode?.some(.alpha))
                        Text(L10n.key("Luma")).tag(TrackMatteMode?.some(.luma))
                        Text(L10n.key("Inverted Alpha")).tag(TrackMatteMode?.some(.invertedAlpha))
                        Text(L10n.key("Inverted Luma")).tag(TrackMatteMode?.some(.invertedLuma))
                    }
                    
                    HStack {
                        Text(L10n.key("Track Matte Clip ID"))
                        TextField("", text: Binding(
                            get: { clip.trackMatteId ?? "" },
                            set: { val in
                                editor.commitClipProperties(clipIds: [clip.id]) { $0.trackMatteId = val.isEmpty ? nil : val }
                            }
                        ))
                    }
                }
                
                EditorPanelGroup(L10n.key("Layer Type"), contentSpacing: AppTheme.Spacing.sm) {
                    Toggle(L10n.key("Adjustment Layer"), isOn: Binding(
                        get: { clip.isAdjustmentLayer ?? false },
                        set: { val in
                            editor.commitClipProperties(clipIds: [clip.id]) { $0.isAdjustmentLayer = val }
                        }
                    ))
                    
                    Toggle(L10n.key("Holdout"), isOn: Binding(
                        get: { clip.isHoldout ?? false },
                        set: { val in
                            editor.commitClipProperties(clipIds: [clip.id]) { $0.isHoldout = val }
                        }
                    ))
                }
            }
            .padding(AppTheme.Spacing.md)
        )
    }
}
