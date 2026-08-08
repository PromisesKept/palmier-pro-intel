import CoreImage
import Foundation
import Vision

public enum RotoscopingEngine {
    /// Evaluates AI Person/Foreground Segmentation mask on a CVPixelBuffer frame off the main thread
    public static func generateMask(
        framePixelBuffer: CVPixelBuffer,
        spec: RotoscopingSpec
    ) async throws -> CIImage? {
        guard spec.isEnabled else { return nil }

        let request = VNGeneratePersonSegmentationRequest()
        request.qualityLevel = .accurate
        request.outputPixelFormat = kCVPixelFormatType_OneComponent8

        let handler = VNSequenceRequestHandler()
        try handler.perform([request], on: framePixelBuffer)

        guard let result = request.results?.first as? VNPixelBufferObservation else {
            return nil
        }

        var maskImage = CIImage(cvPixelBuffer: result.pixelBuffer)

        // Edge refinement: Erosion / Dilation
        if abs(spec.erosionDilation) > 0.1 {
            let filterName = spec.erosionDilation > 0 ? "CIMorphologyMaximum" : "CIMorphologyMinimum"
            if let filter = CIFilter(name: filterName) {
                filter.setValue(maskImage, forKey: kCIInputImageKey)
                filter.setValue(Int(abs(spec.erosionDilation)), forKey: "inputRadius")
                if let output = filter.outputImage { maskImage = output }
            }
        }

        // Edge refinement: Edge softness blur
        if spec.edgeSoftness > 0.1 {
            if let blurFilter = CIFilter(name: "CIGaussianBlur") {
                blurFilter.setValue(maskImage, forKey: kCIInputImageKey)
                blurFilter.setValue(spec.edgeSoftness, forKey: kCIInputRadiusKey)
                if let output = blurFilter.outputImage { maskImage = output }
            }
        }

        // Invert mask for background removal vs subject extraction
        if spec.isInverted {
            if let invertFilter = CIFilter(name: "CIColorInvert") {
                invertFilter.setValue(maskImage, forKey: kCIInputImageKey)
                if let output = invertFilter.outputImage { maskImage = output }
            }
        }

        return maskImage
    }
}
