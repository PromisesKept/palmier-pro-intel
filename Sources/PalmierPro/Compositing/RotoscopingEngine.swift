import CoreImage
import Foundation
import Vision

public enum RotoscopingEngine {
    // Render-path cache written from background threads. Unsafe but used in transient render passes.
    nonisolated(unsafe) static var previousMaskCache: [String: CIImage] = [:]

    public static func generateMask(
        framePixelBuffer: CVPixelBuffer,
        spec: RotoscopingSpec,
        clipId: String,
        frame: Int
    ) async throws -> CIImage? {
        guard let mask = try await generateMask(framePixelBuffer: framePixelBuffer, spec: spec, frame: frame) else { return nil }
        
        var finalMask = mask
        if spec.temporalConsistency {
            let cacheKey = "\(clipId):\(frame - 1)"
            if let prevMask = previousMaskCache[cacheKey] {
                if let dissolve = CIFilter(name: "CIDissolveTransition") {
                    dissolve.setValue(prevMask, forKey: kCIInputImageKey)
                    dissolve.setValue(finalMask, forKey: kCIInputTargetImageKey)
                    dissolve.setValue(spec.temporalBlend, forKey: kCIInputTimeKey)
                    if let out = dissolve.outputImage {
                        finalMask = out
                    }
                }
            }
            
            let keysToKeep = (frame-8...frame).map { "\(clipId):\($0)" }
            previousMaskCache = previousMaskCache.filter { keysToKeep.contains($0.key) }
            previousMaskCache["\(clipId):\(frame)"] = finalMask
        }
        return finalMask
    }

    /// Evaluates AI Person/Foreground Segmentation mask on a CVPixelBuffer frame off the main thread
    public static func generateMask(
        framePixelBuffer: CVPixelBuffer,
        spec: RotoscopingSpec
    ) async throws -> CIImage? {
        return try await generateMask(framePixelBuffer: framePixelBuffer, spec: spec, frame: 0)
    }

    private static func generateMask(
        framePixelBuffer: CVPixelBuffer,
        spec: RotoscopingSpec,
        frame: Int
    ) async throws -> CIImage? {
        guard spec.isEnabled else { return nil }

        var maskImage: CIImage?

        if spec.mode == .objectSaliency || spec.mode == .foregroundObject || spec.useObjectSaliency {
            if #available(macOS 14.0, *) {
                maskImage = try await objectSaliencyMask(framePixelBuffer: framePixelBuffer, spec: spec)
            } else {
                maskImage = try personSegmentationMask(framePixelBuffer: framePixelBuffer, spec: spec)
            }
        } else {
            maskImage = try personSegmentationMask(framePixelBuffer: framePixelBuffer, spec: spec)
        }

        guard var finalMask = maskImage else { return nil }

        // Edge refinement: Erosion / Dilation
        if abs(spec.erosionDilation) > 0.1 {
            let filterName = spec.erosionDilation > 0 ? "CIMorphologyMaximum" : "CIMorphologyMinimum"
            if let filter = CIFilter(name: filterName) {
                filter.setValue(finalMask, forKey: kCIInputImageKey)
                filter.setValue(Int(abs(spec.erosionDilation)), forKey: "inputRadius")
                if let output = filter.outputImage { finalMask = output }
            }
        }

        // Edge refinement: Edge softness blur
        if spec.edgeSoftness > 0.1 {
            if let blurFilter = CIFilter(name: "CIGaussianBlur") {
                blurFilter.setValue(finalMask, forKey: kCIInputImageKey)
                blurFilter.setValue(spec.edgeSoftness, forKey: kCIInputRadiusKey)
                if let output = blurFilter.outputImage { finalMask = output }
            }
        }

        let source = CIImage(cvPixelBuffer: framePixelBuffer)

        // Edge matting / Hair refinement
        if spec.hairRefinement {
            finalMask = applyHairRefinement(mask: finalMask, source: source, radius: spec.mattingRadius)
        }

        // Brush corrections
        if !spec.brushCorrections.isEmpty {
            finalMask = applyBrushCorrections(mask: finalMask, corrections: spec.brushCorrections, frame: frame, extent: source.extent)
        }

        // Invert mask for background removal vs subject extraction
        if spec.isInverted {
            if let invertFilter = CIFilter(name: "CIColorInvert") {
                invertFilter.setValue(finalMask, forKey: kCIInputImageKey)
                if let output = invertFilter.outputImage { finalMask = output }
            }
        }

        return finalMask
    }

    private static func personSegmentationMask(framePixelBuffer: CVPixelBuffer, spec: RotoscopingSpec) throws -> CIImage? {
        let request = VNGeneratePersonSegmentationRequest()
        request.qualityLevel = .accurate
        request.outputPixelFormat = kCVPixelFormatType_OneComponent8

        let handler = VNSequenceRequestHandler()
        try handler.perform([request], on: framePixelBuffer)

        guard let result = request.results?.first as? VNPixelBufferObservation else {
            return nil
        }
        return CIImage(cvPixelBuffer: result.pixelBuffer)
    }

    @available(macOS 14.0, *)
    private static func objectSaliencyMask(framePixelBuffer: CVPixelBuffer, spec: RotoscopingSpec) async throws -> CIImage? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cvPixelBuffer: framePixelBuffer)
        try handler.perform([request])

        guard let result = request.results?.first as? VNInstanceMaskObservation else { return nil }
        
        let instances = result.allInstances
        let maskBuffer = try result.generateScaledMaskForImage(forInstances: instances, from: handler)
        
        if let label = spec.subjectLabel, !label.isEmpty {
            let classifyRequest = VNClassifyImageRequest()
            try handler.perform([classifyRequest])
            let hasMatch = classifyRequest.results?.contains(where: { $0.identifier.localizedCaseInsensitiveContains(label) }) ?? false
            if !hasMatch {
                return nil
            }
        }
        
        return CIImage(cvPixelBuffer: maskBuffer)
    }

    private static func applyHairRefinement(mask: CIImage, source: CIImage, radius: Double) -> CIImage {
        if let filter = CIFilter(name: "CIGuidedFilter") {
            filter.setValue(mask, forKey: kCIInputImageKey)
            filter.setValue(source, forKey: "inputGuideImage")
            filter.setValue(radius, forKey: "inputRadius")
            filter.setValue(0.01, forKey: "inputEpsilon")
            if let output = filter.outputImage { return output }
        } else if let filter = CIFilter(name: "CIEdgePreserveUpsampleFilter") {
            filter.setValue(mask, forKey: kCIInputImageKey)
            filter.setValue(source, forKey: "inputSmallImage")
            if let output = filter.outputImage { return output }
        }
        return mask
    }

    private static func applyBrushCorrections(mask: CIImage, corrections: [RotoBrushCorrection], frame: Int, extent: CGRect) -> CIImage {
        var result = mask
        for correction in corrections where correction.frame == frame {
            var strokes: CIImage?
            let brushRadius = correction.radius * max(extent.width, extent.height)
            
            for point in correction.points {
                let px = point.x * extent.width
                let py = point.y * extent.height
                let center = CIVector(x: px, y: py)
                
                if let radial = CIFilter(name: "CIRadialGradient") {
                    radial.setValue(center, forKey: kCIInputCenterKey)
                    radial.setValue(brushRadius, forKey: "inputRadius0")
                    radial.setValue(brushRadius * 1.5, forKey: "inputRadius1")
                    
                    let color = CIColor.white
                    radial.setValue(color, forKey: "inputColor0")
                    radial.setValue(CIColor.clear, forKey: "inputColor1")
                    
                    if let stroke = radial.outputImage?.cropped(to: extent) {
                        if let existing = strokes {
                            if let composite = CIFilter(name: "CIMaximumCompositing") {
                                composite.setValue(stroke, forKey: kCIInputImageKey)
                                composite.setValue(existing, forKey: kCIInputBackgroundImageKey)
                                strokes = composite.outputImage
                            }
                        } else {
                            strokes = stroke
                        }
                    }
                }
            }
            
            if let strokes = strokes {
                let blendMode = correction.isAdd ? "CISourceOverCompositing" : "CISourceOutCompositing"
                if let blend = CIFilter(name: blendMode) {
                    blend.setValue(strokes, forKey: kCIInputImageKey)
                    blend.setValue(result, forKey: kCIInputBackgroundImageKey)
                    if let out = blend.outputImage {
                        result = out
                    }
                }
            }
        }
        return result
    }
}
