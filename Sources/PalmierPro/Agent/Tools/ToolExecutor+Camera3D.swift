import Foundation

extension ToolExecutor {
    func set3DCamera(_ editor: EditorViewModel, _ args: [String: Any]) async throws -> String {
        
        
        let cameraName = args["camera_name"] as? String
        
        editor.undo.perform("Set 3D Camera") {
            var cameraIndex: Int?
            
            if let name = cameraName {
                if let idx = editor.timeline.cameras.firstIndex(where: { $0.name == name }) {
                    cameraIndex = idx
                } else {
                    let newCam = Camera3D(name: name)
                    editor.timeline.cameras.append(newCam)
                    cameraIndex = editor.timeline.cameras.count - 1
                }
            } else {
                if let idx = editor.timeline.cameras.firstIndex(where: { $0.isActive }) {
                    cameraIndex = idx
                } else if !editor.timeline.cameras.isEmpty {
                    cameraIndex = 0
                } else {
                    let newCam = Camera3D()
                    editor.timeline.cameras.append(newCam)
                    cameraIndex = 0
                }
            }
            
            guard let idx = cameraIndex else { return }
            
            for i in editor.timeline.cameras.indices {
                editor.timeline.cameras[i].isActive = (i == idx)
            }
            
            if let posX = (args["position_x"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].position.x = posX
            }
            if let posY = (args["position_y"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].position.y = posY
            }
            if let posZ = (args["position_z"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].position.z = posZ
            }
            
            if let rotX = (args["rotation_x"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].rotation.x = rotX
            }
            if let rotY = (args["rotation_y"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].rotation.y = rotY
            }
            if let rotZ = (args["rotation_z"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].rotation.z = rotZ
            }
            
            if let fov = (args["fov"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].fov = fov
            }
            if let zoom = (args["zoom"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].zoom = zoom
            }
            
            if let depthOfField = args["depth_of_field"] as? Bool {
                editor.timeline.cameras[idx].depthOfField = depthOfField
            }
            if let focusDist = (args["focus_distance"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].focusDistance = focusDist
            }
            if let aperture = (args["aperture"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].apertureSize = aperture
            }
            
            if let shake = args["shake"] as? Bool {
                editor.timeline.cameras[idx].isShakeEnabled = shake
            }
            if let shakeAmp = (args["shake_amplitude"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].shakeAmplitude = shakeAmp
            }
            if let shakeFreq = (args["shake_frequency"] as? NSNumber)?.doubleValue {
                editor.timeline.cameras[idx].shakeFrequency = shakeFreq
            }
            
            if let clipIds = args["clip_ids"] as? [String] {
                for trackIdx in editor.timeline.tracks.indices {
                    for clipIdx in editor.timeline.tracks[trackIdx].clips.indices {
                        if clipIds.contains(editor.timeline.tracks[trackIdx].clips[clipIdx].id) {
                            editor.timeline.tracks[trackIdx].clips[clipIdx].is3DLayer = true
                            if let z = (args["position_z"] as? NSNumber)?.doubleValue {
                                editor.timeline.tracks[trackIdx].clips[clipIdx].positionZ = z
                            }
                        }
                    }
                }
            }
        }
        
        editor.notifyTimelineChanged()
        return "Successfully updated 3D camera and/or 3D layers."
    }
}
