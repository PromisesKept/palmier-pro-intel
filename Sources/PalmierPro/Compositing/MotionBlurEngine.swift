import CoreGraphics
import CoreImage
import Foundation

public enum MotionBlurEngine {
    /// Renders Directional Motion Blur on a CIImage using velocity vector and shutter spec
    public static func applyMotionBlur(
        to image: CIImage,
        velocity: CGPoint,
        spec: MotionBlurSpec
    ) -> CIImage {
        guard spec.isEnabled else { return image }

        let speed = sqrt(velocity.x * velocity.x + velocity.y * velocity.y)
        guard speed > 0.5 else { return image } // Skip negligible motion

        let shutterMultiplier = spec.shutterAngle / 360.0
        let blurRadius = speed * shutterMultiplier

        let angleRadians = atan2(Double(velocity.y), Double(velocity.x))

        // Apply Core Image Directional Motion Blur filter
        guard let filter = CIFilter(name: "CIMotionBlur") else { return image }
        filter.setValue(image, forKey: kCIInputImageKey)
        filter.setValue(blurRadius, forKey: kCIInputRadiusKey)
        filter.setValue(angleRadians, forKey: kCIInputAngleKey)

        return filter.outputImage ?? image
    }

    /// Computes adaptive sample count based on velocity magnitude
    public static func computeAdaptiveSamples(velocity: CGPoint, baseSamples: Int) -> Int {
        let speed = sqrt(velocity.x * velocity.x + velocity.y * velocity.y)
        if speed > 50.0 {
            return min(64, baseSamples * 2)
        } else if speed < 5.0 {
            return max(2, baseSamples / 2)
        }
        return baseSamples
    }
}
