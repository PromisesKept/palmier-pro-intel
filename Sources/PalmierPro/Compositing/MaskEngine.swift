import CoreGraphics
import CoreImage
import Foundation

public enum MaskEngine {
    /// Generates CGPath for a VectorMask in target bounds
    public static func makePath(mask: VectorMask, in bounds: CGRect) -> CGPath {
        let path = CGMutablePath()
        guard mask.points.count >= 2 else { return path }

        let first = mask.points[0].point
        path.move(to: CGPoint(x: bounds.minX + first.x * bounds.width, y: bounds.minY + first.y * bounds.height))

        for i in 0..<(mask.points.count - 1) {
            let p0 = mask.points[i]
            let p1 = mask.points[i + 1]
            let c1 = CGPoint(x: bounds.minX + (p0.point.x + p0.outHandle.x) * bounds.width, y: bounds.minY + (p0.point.y + p0.outHandle.y) * bounds.height)
            let c2 = CGPoint(x: bounds.minX + (p1.point.x + p1.inHandle.x) * bounds.width, y: bounds.minY + (p1.point.y + p1.inHandle.y) * bounds.height)
            let end = CGPoint(x: bounds.minX + p1.point.x * bounds.width, y: bounds.minY + p1.point.y * bounds.height)
            path.addCurve(to: end, control1: c1, control2: c2)
        }
        path.closeSubpath()
        return path
    }

    /// Applies Mask Feather softness using Core Image CIGaussianBlur
    public static func applyFeather(maskImage: CIImage, featherRadius: Double) -> CIImage {
        guard featherRadius > 0 else { return maskImage }
        guard let filter = CIFilter(name: "CIGaussianBlur") else { return maskImage }
        filter.setValue(maskImage, forKey: kCIInputImageKey)
        filter.setValue(featherRadius, forKey: kCIInputRadiusKey)
        return filter.outputImage ?? maskImage
    }

    /// Combines two mask CIImages using Boolean BlendMode (Add, Subtract, Intersect)
    public static func combineMasks(
        baseMask: CIImage,
        newMask: CIImage,
        mode: MaskBlendMode
    ) -> CIImage {
        let filterName: String
        switch mode {
        case .add: filterName = "CISourceOverCompositing"
        case .subtract: filterName = "CISourceOutCompositing"
        case .intersect: filterName = "CISourceInCompositing"
        }

        guard let filter = CIFilter(name: filterName) else { return baseMask }
        filter.setValue(newMask, forKey: kCIInputImageKey)
        filter.setValue(baseMask, forKey: kCIInputBackgroundImageKey)
        return filter.outputImage ?? baseMask
    }
}
