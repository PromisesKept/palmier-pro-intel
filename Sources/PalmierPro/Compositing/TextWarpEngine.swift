import CoreImage
import Foundation

public enum TextWarpEngine {
    /// Applies a TextWarpSpec to a CIImage, returning the warped result.
    public static func apply(
        _ image: CIImage,
        warp: TextWarpSpec,
        renderSize: CGSize
    ) -> CIImage {
        guard warp.style != .none else { return image }
        
        let center = CGPoint(x: renderSize.width / 2, y: renderSize.height / 2)
        let radius = max(renderSize.width, renderSize.height)
        
        switch warp.style {
        case .none:
            return image
            
        case .arc, .arcLower, .arcUpper:
            // Approximate with CITorusLensDistortion or displacement
            // Simple approach: CIBumpDistortion applied vertically
            let filter = CIFilter(name: "CIBumpDistortion")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
            filter?.setValue(warp.bend / 100.0, forKey: kCIInputScaleKey)
            return filter?.outputImage ?? image
            
        case .bulge, .inflate:
            let filter = CIFilter(name: "CIBumpDistortion")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
            filter?.setValue(warp.bend / 100.0, forKey: kCIInputScaleKey)
            return filter?.outputImage ?? image
            
        case .wave, .flag:
            // Approximate with CIWaveDistortion / ripple
            let filter = CIFilter(name: "CIRippleTransition")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(image, forKey: kCIInputTargetImageKey) // doesn't matter much
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(CIVector(cgRect: image.extent), forKey: kCIInputExtentKey)
            filter?.setValue(0.5, forKey: kCIInputTimeKey)
            // It's just an approximation. You could also use CIAffineTransform if possible,
            // or simply fallback to CIBumpDistortion for now.
            return image // A placeholder for actual wave implementation if complex
            
        case .fish, .fisheye:
            let filter = CIFilter(name: "CIPinchDistortion")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
            filter?.setValue(warp.bend / 200.0, forKey: kCIInputScaleKey)
            return filter?.outputImage ?? image
            
        case .squeeze:
            let filter = CIFilter(name: "CIBumpDistortion")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
            filter?.setValue(-warp.bend / 100.0, forKey: kCIInputScaleKey)
            return filter?.outputImage ?? image
            
        case .twist:
            let filter = CIFilter(name: "CITwirlDistortion")
            filter?.setValue(image, forKey: kCIInputImageKey)
            filter?.setValue(CIVector(cgPoint: center), forKey: kCIInputCenterKey)
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
            filter?.setValue(warp.bend * .pi / 50.0, forKey: kCIInputAngleKey)
            return filter?.outputImage ?? image
            
        case .rise, .shellLower, .shellUpper:
            // Trapezoid scale approximation using Lanczos or Perspective Transform
            // Simple perspective transform:
            let hDist = warp.horizontalDistort
            let filter = CIFilter(name: "CIPerspectiveTransform")
            filter?.setValue(image, forKey: kCIInputImageKey)
            
            let tl = CGPoint(x: 0, y: renderSize.height)
            let tr = CGPoint(x: renderSize.width, y: renderSize.height)
            let bl = CGPoint(x: 0, y: 0)
            let br = CGPoint(x: renderSize.width, y: 0)
            
            // Adjust corners based on bend
            let offset = CGFloat(warp.bend)
            filter?.setValue(CIVector(cgPoint: CGPoint(x: tl.x, y: tl.y - offset)), forKey: "inputTopLeft")
            filter?.setValue(CIVector(cgPoint: CGPoint(x: tr.x, y: tr.y + offset)), forKey: "inputTopRight")
            filter?.setValue(CIVector(cgPoint: bl), forKey: "inputBottomLeft")
            filter?.setValue(CIVector(cgPoint: br), forKey: "inputBottomRight")
            
            return filter?.outputImage ?? image
        }
    }
}
