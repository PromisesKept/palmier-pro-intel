import CoreGraphics
import CoreImage
import Foundation

public enum DeformerEngine {
    /// Applies all enabled deformers to a CIImage.
    public static func apply(
        _ image: CIImage,
        deformers: [DeformerSpec],
        frame: Int,
        renderSize: CGSize
    ) -> CIImage {
        var output = image
        var resolvedDeformers = deformers
        
        // Pre-pass 1: Evaluate keyframe tracks for all puppet pins
        for i in 0..<resolvedDeformers.count where resolvedDeformers[i].type == .puppetPin {
            for j in 0..<resolvedDeformers[i].puppetPins.count {
                if let track = resolvedDeformers[i].puppetPins[j].positionTrack, track.isActive {
                    let original = resolvedDeformers[i].puppetPins[j].originalPosition
                    let pair = track.sample(at: frame, fallback: AnimPair(a: original.x, b: original.y))
                    resolvedDeformers[i].puppetPins[j].currentPosition = CGPoint(x: pair.a, y: pair.b)
                }
                if resolvedDeformers[i].puppetPins[j].isFixed {
                    resolvedDeformers[i].puppetPins[j].currentPosition = resolvedDeformers[i].puppetPins[j].originalPosition
                }
            }
        }
        
        // Pre-pass 2: Resolve spring joints on puppet pins
        for deformer in resolvedDeformers where deformer.type == .springJoint && deformer.enabled {
            guard let pinAId = deformer.springPinAId, let pinBId = deformer.springPinBId else { continue }
            var pinA: PuppetPin?
            var pinB: PuppetPin?
            var targetDeformerIdx: Int?
            var targetPinBIdx: Int?
            
            for (j, d) in resolvedDeformers.enumerated() where d.type == .puppetPin {
                if let idx = d.puppetPins.firstIndex(where: { $0.id == pinAId }) { pinA = d.puppetPins[idx] }
                if let idx = d.puppetPins.firstIndex(where: { $0.id == pinBId }) {
                    pinB = d.puppetPins[idx]
                    targetDeformerIdx = j
                    targetPinBIdx = idx
                }
            }
            
            if let pinA = pinA, var pinB = pinB, let j = targetDeformerIdx, let pIdx = targetPinBIdx {
                let dx = pinA.currentPosition.x - pinB.currentPosition.x
                let dy = pinA.currentPosition.y - pinB.currentPosition.y
                let dist = sqrt(dx*dx + dy*dy)
                if dist > 0.0001 {
                    let dir = CGPoint(x: dx/dist, y: dy/dist)
                    let displacementMag = deformer.springRestLength * (1.0 - exp(-deformer.springStiffness * Double(frame) / 30.0))
                    pinB.currentPosition.x += dir.x * displacementMag
                    pinB.currentPosition.y += dir.y * displacementMag
                    resolvedDeformers[j].puppetPins[pIdx] = pinB
                }
            }
        }
        
        // Apply deformers
        for deformer in resolvedDeformers where deformer.enabled {
            switch deformer.type {
            case .puppetPin:
                output = applyPuppetPins(output, pins: deformer.puppetPins, renderSize: renderSize)
            case .meshWarp:
                if let grid = deformer.meshGrid {
                    output = applyMeshWarp(output, grid: grid, renderSize: renderSize)
                }
            case .bezierWarp:
                output = applyBezierWarp(output, corners: deformer.bezierCorners, renderSize: renderSize)
            case .bend:
                output = applyBend(output, amount: deformer.amount, axis: deformer.axis, renderSize: renderSize)
            case .twist:
                output = applyTwist(output, amount: deformer.amount, axis: deformer.axis, renderSize: renderSize)
            case .springJoint:
                break // Handled in pre-pass
            }
        }
        return output
    }

    private static func applyPuppetPins(_ image: CIImage, pins: [PuppetPin], renderSize: CGSize) -> CIImage {
        guard !pins.isEmpty else { return image }
        
        var maxDisplacement: CGFloat = 0
        let displacements = pins.map { pin -> CGPoint in
            let dx = pin.currentPosition.x - pin.originalPosition.x
            let dy = pin.currentPosition.y - pin.originalPosition.y
            let dist = sqrt(dx*dx + dy*dy)
            maxDisplacement = max(maxDisplacement, dist)
            return CGPoint(x: dx, y: dy)
        }
        
        if maxDisplacement < 0.0001 { return image }
        
        let gridSize = CGSize(width: 64, height: 64)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
        
        guard let context = CGContext(
            data: nil,
            width: Int(gridSize.width),
            height: Int(gridSize.height),
            bitsPerComponent: 32,
            bytesPerRow: Int(gridSize.width) * 16,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ), let data = context.data else {
            return image
        }
        
        let floatData = data.bindMemory(to: Float.self, capacity: Int(gridSize.width * gridSize.height * 4))
        
        let scaleX = renderSize.width
        let scaleY = renderSize.height
        let aspect = renderSize.width / renderSize.height
        let maxDim = max(scaleX, scaleY)
        
        for y in 0..<Int(gridSize.height) {
            for x in 0..<Int(gridSize.width) {
                let u = CGFloat(x) / CGFloat(gridSize.width - 1)
                let v = CGFloat(y) / CGFloat(gridSize.height - 1)
                let px = CGPoint(x: u, y: v)
                
                var weightSum: CGFloat = 0
                var dispX: CGFloat = 0
                var dispY: CGFloat = 0
                
                for i in 0..<pins.count {
                    let pin = pins[i]
                    let dx = (px.x - pin.originalPosition.x)
                    let dy = (px.y - pin.originalPosition.y) / aspect
                    let distSq = dx*dx + dy*dy
                    let weight = 1.0 / max(distSq, 0.0001)
                    
                    weightSum += weight
                    dispX += displacements[i].x * weight
                    dispY += displacements[i].y * weight
                }
                
                if weightSum > 0 {
                    dispX /= weightSum
                    dispY /= weightSum
                }
                
                let normX = (dispX * scaleX / maxDim) + 0.5
                let normY = (dispY * scaleY / maxDim) + 0.5
                
                let idx = (y * Int(gridSize.width) + x) * 4
                floatData[idx] = Float(normX)
                floatData[idx + 1] = Float(normY)
                floatData[idx + 2] = 0
                floatData[idx + 3] = 1.0
            }
        }
        
        guard let cgImage = context.makeImage() else { return image }
        var dispImage = CIImage(cgImage: cgImage)
        
        if let filter = CIFilter(name: "CILanczosScaleTransform") {
            filter.setValue(dispImage, forKey: kCIInputImageKey)
            filter.setValue(renderSize.width / gridSize.width, forKey: kCIInputScaleKey)
            filter.setValue(1.0, forKey: kCIInputAspectRatioKey)
            dispImage = filter.outputImage ?? dispImage
        }
        
        if let distort = CIFilter(name: "CIDisplacementDistortion") {
            distort.setValue(image, forKey: kCIInputImageKey)
            distort.setValue(dispImage, forKey: "inputDisplacementImage")
            distort.setValue(maxDim, forKey: kCIInputScaleKey)
            return distort.outputImage ?? image
        }
        
        return image
    }

    private static func applyMeshWarp(_ image: CIImage, grid: MeshWarpGrid, renderSize: CGSize) -> CIImage {
        let cols = grid.cols
        let rows = grid.rows
        let gridSize = CGSize(width: cols + 1, height: rows + 1)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
        
        guard let context = CGContext(
            data: nil,
            width: Int(gridSize.width),
            height: Int(gridSize.height),
            bitsPerComponent: 32,
            bytesPerRow: Int(gridSize.width) * 16,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ), let data = context.data else {
            return image
        }
        
        let floatData = data.bindMemory(to: Float.self, capacity: Int(gridSize.width * gridSize.height * 4))
        let maxDim = max(renderSize.width, renderSize.height)
        
        for y in 0...rows {
            for x in 0...cols {
                let idx = y * (cols + 1) + x
                if idx < grid.displacements.count {
                    let disp = grid.displacements[idx]
                    let normX = (disp.x * renderSize.width / maxDim) + 0.5
                    let normY = (disp.y * renderSize.height / maxDim) + 0.5
                    let pixelIdx = (y * Int(gridSize.width) + x) * 4
                    floatData[pixelIdx] = Float(normX)
                    floatData[pixelIdx + 1] = Float(normY)
                    floatData[pixelIdx + 2] = 0
                    floatData[pixelIdx + 3] = 1.0
                }
            }
        }
        
        guard let cgImage = context.makeImage() else { return image }
        var dispImage = CIImage(cgImage: cgImage)
        
        if let filter = CIFilter(name: "CILanczosScaleTransform") {
            filter.setValue(dispImage, forKey: kCIInputImageKey)
            filter.setValue(renderSize.width / gridSize.width, forKey: kCIInputScaleKey)
            filter.setValue(1.0, forKey: kCIInputAspectRatioKey)
            dispImage = filter.outputImage ?? dispImage
        }
        
        if let distort = CIFilter(name: "CIDisplacementDistortion") {
            distort.setValue(image, forKey: kCIInputImageKey)
            distort.setValue(dispImage, forKey: "inputDisplacementImage")
            distort.setValue(maxDim, forKey: kCIInputScaleKey)
            return distort.outputImage ?? image
        }
        
        return image
    }

    private static func applyBezierWarp(_ image: CIImage, corners: [CGPoint], renderSize: CGSize) -> CIImage {
        guard corners.count == 4 else { return image }
        let tl = corners[0]
        let tr = corners[1]
        let br = corners[2]
        let bl = corners[3]
        
        if let filter = CIFilter(name: "CIPerspectiveTransform") {
            filter.setValue(image, forKey: kCIInputImageKey)
            filter.setValue(CIVector(cgPoint: CGPoint(x: tl.x * renderSize.width, y: (1-tl.y) * renderSize.height)), forKey: "inputTopLeft")
            filter.setValue(CIVector(cgPoint: CGPoint(x: tr.x * renderSize.width, y: (1-tr.y) * renderSize.height)), forKey: "inputTopRight")
            filter.setValue(CIVector(cgPoint: CGPoint(x: br.x * renderSize.width, y: (1-br.y) * renderSize.height)), forKey: "inputBottomRight")
            filter.setValue(CIVector(cgPoint: CGPoint(x: bl.x * renderSize.width, y: (1-bl.y) * renderSize.height)), forKey: "inputBottomLeft")
            return filter.outputImage ?? image
        }
        
        return image
    }

    private static func applyBend(_ image: CIImage, amount: Double, axis: CGPoint, renderSize: CGSize) -> CIImage {
        guard abs(amount) > 0.001 else { return image }
        let gridSize = CGSize(width: 64, height: 64)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
        
        guard let context = CGContext(
            data: nil,
            width: Int(gridSize.width),
            height: Int(gridSize.height),
            bitsPerComponent: 32,
            bytesPerRow: Int(gridSize.width) * 16,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ), let data = context.data else {
            return image
        }
        
        let floatData = data.bindMemory(to: Float.self, capacity: Int(gridSize.width * gridSize.height * 4))
        let maxDim = max(renderSize.width, renderSize.height)
        let bendFactor = CGFloat(amount) / 100.0
        
        for y in 0..<Int(gridSize.height) {
            for x in 0..<Int(gridSize.width) {
                let v = CGFloat(y) / CGFloat(gridSize.height - 1)
                let bendArc = bendFactor * sin(.pi * v)
                let normX = 0.5 - (bendArc * renderSize.width / maxDim)
                let normY: CGFloat = 0.5
                let idx = (y * Int(gridSize.width) + x) * 4
                floatData[idx] = Float(normX)
                floatData[idx + 1] = Float(normY)
                floatData[idx + 2] = 0
                floatData[idx + 3] = 1.0
            }
        }
        
        guard let cgImage = context.makeImage() else { return image }
        var dispImage = CIImage(cgImage: cgImage)
        
        if let filter = CIFilter(name: "CILanczosScaleTransform") {
            filter.setValue(dispImage, forKey: kCIInputImageKey)
            filter.setValue(renderSize.width / gridSize.width, forKey: kCIInputScaleKey)
            filter.setValue(1.0, forKey: kCIInputAspectRatioKey)
            dispImage = filter.outputImage ?? dispImage
        }
        
        if let distort = CIFilter(name: "CIDisplacementDistortion") {
            distort.setValue(image, forKey: kCIInputImageKey)
            distort.setValue(dispImage, forKey: "inputDisplacementImage")
            distort.setValue(maxDim, forKey: kCIInputScaleKey)
            return distort.outputImage ?? image
        }
        return image
    }

    private static func applyTwist(_ image: CIImage, amount: Double, axis: CGPoint, renderSize: CGSize) -> CIImage {
        if let filter = CIFilter(name: "CITwirlDistortion") {
            filter.setValue(image, forKey: kCIInputImageKey)
            filter.setValue(CIVector(cgPoint: CGPoint(x: axis.x * renderSize.width, y: (1-axis.y) * renderSize.height)), forKey: kCIInputCenterKey)
            filter.setValue(amount * .pi / 180.0, forKey: kCIInputAngleKey)
            filter.setValue(max(renderSize.width, renderSize.height), forKey: kCIInputRadiusKey)
            return filter.outputImage ?? image
        }
        return image
    }
}
