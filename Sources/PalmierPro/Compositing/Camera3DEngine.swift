import Foundation
import CoreGraphics
import CoreImage

enum Camera3DEngine {
    /// Projects a 2D canvas-normalized rect through a Camera3D perspective at `frame`.
    /// Returns the affine transform to apply to the layer in render space.
    static func projectionTransform(
        for clip: Clip,
        camera: Camera3D?,
        frame: Int,
        renderSize: CGSize
    ) -> CGAffineTransform {
        guard clip.is3DLayer == true, let camera = camera, camera.isActive else {
            return .identity
        }
        
        let positionZ: Double
        if let track = clip.positionZTrack, track.isActive {
            positionZ = track.sample(at: frame - clip.startFrame, fallback: clip.positionZ ?? 0)
        } else {
            positionZ = clip.positionZ ?? 0
        }
        
        let fov: Double
        if let fovTrack = camera.fovTrack, fovTrack.isActive {
            fov = fovTrack.sample(at: frame, fallback: camera.fov)
        } else {
            fov = camera.fov
        }
        
        let focalLength = 1.0 / tan(fov / 2.0 * .pi / 180.0)
        let scale = focalLength / (focalLength + positionZ)
        
        var t = CGAffineTransform.identity
        t = t.translatedBy(x: renderSize.width / 2.0, y: renderSize.height / 2.0)
        t = t.scaledBy(x: scale, y: scale)
        t = t.translatedBy(x: -renderSize.width / 2.0, y: -renderSize.height / 2.0)
        
        if camera.isShakeEnabled {
            let fps = 30.0
            let time = Double(frame) / fps
            let offset = sin(2.0 * .pi * camera.shakeFrequency * time) * camera.shakeAmplitude
            t = t.translatedBy(x: offset, y: offset)
        }
        
        return t
    }
    
    /// Z-sorts clip layers so farther (higher positionZ) clips render first (bottom).
    static func sortedByDepth(_ layers: [LayerPlan]) -> [LayerPlan] {
        return layers.sorted { a, b in
            let zA = a.clip.positionZ ?? 0
            let zB = b.clip.positionZ ?? 0
            return zA > zB
        }
    }
    
    /// Generates a DOF blur CIImage overlay for layers with depth-of-field.
    static func depthOfFieldEffect(
        image: CIImage,
        clip: Clip,
        camera: Camera3D,
        frame: Int
    ) -> CIImage {
        guard camera.depthOfField else { return image }
        
        let positionZ: Double
        if let track = clip.positionZTrack, track.isActive {
            positionZ = track.sample(at: frame - clip.startFrame, fallback: clip.positionZ ?? 0)
        } else {
            positionZ = clip.positionZ ?? 0
        }
        
        let blurRadius = abs(positionZ - camera.focusDistance) * camera.apertureSize * 80.0
        if blurRadius < 0.5 {
            return image
        }
        
        let filter = CIFilter(name: "CIGaussianBlur")
        filter?.setValue(image.clampedToExtent(), forKey: kCIInputImageKey)
        filter?.setValue(blurRadius, forKey: kCIInputRadiusKey)
        
        return filter?.outputImage?.cropped(to: image.extent) ?? image
    }
}
