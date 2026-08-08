import SwiftUI

struct CameraInspectorView: View {
    @Environment(EditorViewModel.self) var editor

    private var activeCamera: Camera3D? {
        editor.timeline.cameras.first(where: { $0.isActive }) ?? editor.timeline.cameras.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            EditorPanelGroup(L10n.key("Camera Selection"), contentSpacing: AppTheme.Spacing.sm) {
                if editor.timeline.cameras.isEmpty {
                    Text(L10n.key("No Cameras"))
                        .foregroundColor(.secondary)
                } else {
                    Picker(L10n.key("Camera"), selection: Binding(
                        get: { activeCamera?.id ?? "" },
                        set: { newId in
                            editor.undo.perform("Change Camera") {
                                for i in editor.timeline.cameras.indices {
                                    editor.timeline.cameras[i].isActive = (editor.timeline.cameras[i].id == newId)
                                }
                            }
                        }
                    )) {
                        ForEach(editor.timeline.cameras) { cam in
                            Text(cam.name).tag(cam.id)
                        }
                    }
                }
                
                Button(L10n.key("Add Camera")) {
                    editor.undo.perform("Add Camera") {
                        let newCam = Camera3D(name: "Camera \(editor.timeline.cameras.count + 1)")
                        for i in editor.timeline.cameras.indices {
                            editor.timeline.cameras[i].isActive = false
                        }
                        editor.timeline.cameras.append(newCam)
                    }
                }
            }
            
            if let cam = activeCamera {
                EditorPanelGroup(L10n.key("Transform"), contentSpacing: AppTheme.Spacing.sm) {
                    HStack {
                        Text(L10n.key("Position X"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.position.x },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].position.x = val
                                }
                            }
                        ), in: -10...10, step: 0.1)
                    }
                    HStack {
                        Text(L10n.key("Position Y"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.position.y },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].position.y = val
                                }
                            }
                        ), in: -10...10, step: 0.1)
                    }
                    HStack {
                        Text(L10n.key("Position Z"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.position.z },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].position.z = val
                                }
                            }
                        ), in: -10...10, step: 0.1)
                    }
                    
                    HStack {
                        Text(L10n.key("Rotation X"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.rotation.x },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].rotation.x = val
                                }
                            }
                        ), in: -180...180, step: 1.0)
                    }
                    HStack {
                        Text(L10n.key("Rotation Y"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.rotation.y },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].rotation.y = val
                                }
                            }
                        ), in: -180...180, step: 1.0)
                    }
                    HStack {
                        Text(L10n.key("Rotation Z"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.rotation.z },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].rotation.z = val
                                }
                            }
                        ), in: -180...180, step: 1.0)
                    }
                }
                
                EditorPanelGroup(L10n.key("Lens"), contentSpacing: AppTheme.Spacing.sm) {
                    HStack {
                        Text(L10n.key("FOV"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.fov },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].fov = val
                                }
                            }
                        ), in: 10...170, step: 1.0)
                        Text(String(format: "%.0f°", cam.fov))
                            .frame(width: 40)
                    }
                    HStack {
                        Text(L10n.key("Zoom"))
                        Spacer()
                        Slider(value: Binding(
                            get: { cam.zoom },
                            set: { val in
                                if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                    editor.timeline.cameras[idx].zoom = val
                                }
                            }
                        ), in: 0.1...10.0, step: 0.1)
                        Text(String(format: "%.1fx", cam.zoom))
                            .frame(width: 40)
                    }
                }
                
                EditorPanelGroup(L10n.key("Depth of Field"), contentSpacing: AppTheme.Spacing.sm) {
                    Toggle(L10n.key("Enable DOF"), isOn: Binding(
                        get: { cam.depthOfField },
                        set: { val in
                            if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                editor.timeline.cameras[idx].depthOfField = val
                            }
                        }
                    ))
                    
                    if cam.depthOfField {
                        HStack {
                            Text(L10n.key("Focus Distance"))
                            Spacer()
                            Slider(value: Binding(
                                get: { cam.focusDistance },
                                set: { val in
                                    if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                        editor.timeline.cameras[idx].focusDistance = val
                                    }
                                }
                            ), in: 0...1, step: 0.01)
                        }
                        HStack {
                            Text(L10n.key("Aperture"))
                            Spacer()
                            Slider(value: Binding(
                                get: { cam.apertureSize },
                                set: { val in
                                    if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                        editor.timeline.cameras[idx].apertureSize = val
                                    }
                                }
                            ), in: 0...1, step: 0.01)
                        }
                    }
                }
                
                EditorPanelGroup(L10n.key("Camera Shake"), contentSpacing: AppTheme.Spacing.sm) {
                    Toggle(L10n.key("Enable Shake"), isOn: Binding(
                        get: { cam.isShakeEnabled },
                        set: { val in
                            if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                editor.timeline.cameras[idx].isShakeEnabled = val
                            }
                        }
                    ))
                    
                    if cam.isShakeEnabled {
                        HStack {
                            Text(L10n.key("Amplitude"))
                            Spacer()
                            Slider(value: Binding(
                                get: { cam.shakeAmplitude },
                                set: { val in
                                    if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                        editor.timeline.cameras[idx].shakeAmplitude = val
                                    }
                                }
                            ), in: 0...100, step: 1.0)
                        }
                        HStack {
                            Text(L10n.key("Frequency"))
                            Spacer()
                            Slider(value: Binding(
                                get: { cam.shakeFrequency },
                                set: { val in
                                    if let idx = editor.timeline.cameras.firstIndex(where: { $0.id == cam.id }) {
                                        editor.timeline.cameras[idx].shakeFrequency = val
                                    }
                                }
                            ), in: 0.1...30, step: 0.1)
                        }
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
    }
}
