import CoreGraphics
import Foundation

public enum ShapeModifierEngine {
    
    public static func apply(_ path: CGPath, modifiers: [ShapeModifier], frame: Int, fps: Int) -> CGPath {
        var currentPath = path
        
        for modifier in modifiers where modifier.enabled {
            switch modifier.type {
            case .wigglePaths:
                let frequency = modifier.params["frequency"] ?? 4
                let amplitude = modifier.params["amplitude"] ?? 10
                let detail = Int(modifier.params["detail"] ?? 1)
                currentPath = applyWiggle(currentPath, frequency: frequency, amplitude: amplitude, detail: detail, frame: frame, fps: fps)
            case .roughenPaths:
                let roughness = modifier.params["roughness"] ?? 0.5
                let detail = Int(modifier.params["detail"] ?? 2)
                currentPath = applyRoughen(currentPath, roughness: roughness, detail: detail)
            case .offsetPaths:
                let amount = modifier.params["amount"] ?? 10
                currentPath = applyOffset(currentPath, amount: amount)
            case .twist:
                let angle = modifier.params["angle"] ?? 45
                currentPath = applyTwist(currentPath, angle: angle)
            case .puckerBloat:
                let amount = modifier.params["amount"] ?? 0
                currentPath = applyPuckerBloat(currentPath, amount: amount)
            case .zigZag:
                let size = modifier.params["size"] ?? 10
                let ridges = modifier.params["ridges"] ?? 5
                let smooth = modifier.params["smooth"] ?? 0
                currentPath = applyZigZag(currentPath, size: size, ridges: ridges, smooth: smooth)
            case .roundCorners:
                let radius = modifier.params["radius"] ?? 8
                currentPath = applyRoundCorners(currentPath, radius: radius)
            case .mergePaths:
                // No-op at path level
                break
            case .trimPaths:
                let start = modifier.params["start"] ?? 0
                let end = modifier.params["end"] ?? 1
                let offset = modifier.params["offset"] ?? 0
                currentPath = applyTrimPaths(currentPath, start: start, end: end, offset: offset)
            case .taper:
                // Stroke-width variation handled in renderer, pass path through
                break
            }
        }
        
        return currentPath
    }
    
    private static func subdividePath(_ path: CGPath, into count: Int) -> [CGPoint] {
        var points: [CGPoint] = []
        var currentPoint: CGPoint = .zero
        
        path.applyWithBlock { element in
            let ptr = element.pointee
            switch ptr.type {
            case .moveToPoint:
                currentPoint = ptr.points[0]
                if points.isEmpty { points.append(currentPoint) }
            case .addLineToPoint:
                let nextPoint = ptr.points[0]
                let dx = nextPoint.x - currentPoint.x
                let dy = nextPoint.y - currentPoint.y
                let steps = max(1, count)
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    points.append(CGPoint(x: currentPoint.x + dx * t, y: currentPoint.y + dy * t))
                }
                currentPoint = nextPoint
            case .addQuadCurveToPoint:
                currentPoint = ptr.points[1]
                points.append(currentPoint)
            case .addCurveToPoint:
                currentPoint = ptr.points[2]
                points.append(currentPoint)
            case .closeSubpath:
                if let first = points.first {
                    points.append(first)
                }
            @unknown default:
                break
            }
        }
        return points
    }
    
    private static func extractPoints(from path: CGPath) -> [CGPoint] {
        var points = [CGPoint]()
        path.applyWithBlock { element in
            let ptr = element.pointee
            switch ptr.type {
            case .moveToPoint, .addLineToPoint:
                points.append(ptr.points[0])
            case .addQuadCurveToPoint:
                points.append(ptr.points[1])
            case .addCurveToPoint:
                points.append(ptr.points[2])
            default:
                break
            }
        }
        return points
    }
    
    private static func pointsToPath(_ points: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        guard let first = points.first else { return path }
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        return path
    }
    
    private static func applyWiggle(_ path: CGPath, frequency: Double, amplitude: Double, detail: Int, frame: Int, fps: Int) -> CGPath {
        let subdivisions = max(1, detail) * 4
        let pts = subdividePath(path, into: subdivisions)
        let t = Double(frame) / Double(fps)
        
        var newPoints = [CGPoint]()
        for (i, p) in pts.enumerated() {
            let offset = amplitude * sin(2 * .pi * frequency * t + Double(i))
            let offsetY = amplitude * cos(2 * .pi * frequency * t + Double(i))
            newPoints.append(CGPoint(x: p.x + CGFloat(offset), y: p.y + CGFloat(offsetY)))
        }
        return pointsToPath(newPoints)
    }
    
    private static func applyRoughen(_ path: CGPath, roughness: Double, detail: Int) -> CGPath {
        let subdivisions = max(1, detail) * 4
        let pts = subdividePath(path, into: subdivisions)
        
        var newPoints = [CGPoint]()
        for (i, p) in pts.enumerated() {
            let randX = Double((i * 997) % 1000) / 1000.0 - 0.5
            let randY = Double((i * 883) % 1000) / 1000.0 - 0.5
            let offsetX = roughness * 20.0 * randX
            let offsetY = roughness * 20.0 * randY
            newPoints.append(CGPoint(x: p.x + CGFloat(offsetX), y: p.y + CGFloat(offsetY)))
        }
        return pointsToPath(newPoints)
    }
    
    private static func applyOffset(_ path: CGPath, amount: Double) -> CGPath {
        let bbox = path.boundingBoxOfPath
        if bbox.width <= 0 || bbox.height <= 0 { return path }
        
        let center = CGPoint(x: bbox.midX, y: bbox.midY)
        let scaleX = (Double(bbox.width) + amount * 2) / Double(bbox.width)
        let scaleY = (Double(bbox.height) + amount * 2) / Double(bbox.height)
        
        var transform = CGAffineTransform(translationX: center.x, y: center.y)
            .scaledBy(x: CGFloat(scaleX), y: CGFloat(scaleY))
            .translatedBy(x: -center.x, y: -center.y)
        
        return path.copy(using: &transform) ?? path
    }
    
    private static func applyTwist(_ path: CGPath, angle: Double) -> CGPath {
        let bbox = path.boundingBoxOfPath
        let center = CGPoint(x: bbox.midX, y: bbox.midY)
        let maxDist = max(1.0, hypot(bbox.width / 2, bbox.height / 2))
        
        let pts = subdividePath(path, into: 8)
        var newPoints = [CGPoint]()
        
        for p in pts {
            let dx = p.x - center.x
            let dy = p.y - center.y
            let dist = hypot(dx, dy)
            let ptAngle = (angle * (Double(dist) / Double(maxDist))) * .pi / 180.0
            
            let cosA = CGFloat(cos(ptAngle))
            let sinA = CGFloat(sin(ptAngle))
            
            let newX = center.x + dx * cosA - dy * sinA
            let newY = center.y + dx * sinA + dy * cosA
            newPoints.append(CGPoint(x: newX, y: newY))
        }
        return pointsToPath(newPoints)
    }
    
    private static func applyPuckerBloat(_ path: CGPath, amount: Double) -> CGPath {
        let bbox = path.boundingBoxOfPath
        let center = CGPoint(x: bbox.midX, y: bbox.midY)
        let factor = CGFloat(1.0 + amount / 100.0)
        
        let pts = subdividePath(path, into: 4)
        var newPoints = [CGPoint]()
        let maxDist = max(1.0, hypot(bbox.width / 2, bbox.height / 2))
        
        for p in pts {
            let dx = p.x - center.x
            let dy = p.y - center.y
            let dist = hypot(dx, dy)
            let scale = 1.0 + (factor - 1.0) * (1.0 - dist / maxDist)
            let newX = center.x + dx * scale
            let newY = center.y + dy * scale
            newPoints.append(CGPoint(x: newX, y: newY))
        }
        return pointsToPath(newPoints)
    }
    
    private static func applyZigZag(_ path: CGPath, size: Double, ridges: Double, smooth: Double) -> CGPath {
        let count = max(1, Int(ridges))
        let pts = subdividePath(path, into: count)
        guard pts.count > 1 else { return path }
        
        var newPoints = [CGPoint]()
        newPoints.append(pts[0])
        
        for i in 1..<pts.count {
            let prev = newPoints.last ?? pts[i - 1]
            let curr = pts[i]
            let dx = curr.x - prev.x
            let dy = curr.y - prev.y
            let len = hypot(dx, dy)
            if len > 0.001 {
                let perpX = -dy / len
                let perpY = dx / len
                let sign: CGFloat = i % 2 == 0 ? 1.0 : -1.0
                let offsetX = perpX * CGFloat(size) * sign
                let offsetY = perpY * CGFloat(size) * sign
                newPoints.append(CGPoint(x: curr.x + offsetX, y: curr.y + offsetY))
            } else {
                newPoints.append(curr)
            }
        }
        return pointsToPath(newPoints)
    }
    
    private static func applyRoundCorners(_ path: CGPath, radius: Double) -> CGPath {
        guard radius > 0 else { return path }
        let pts = extractPoints(from: path)
        guard pts.count >= 3 else { return path }
        
        let newPath = CGMutablePath()
        let r = CGFloat(radius)
        let count = pts.count
        
        for i in 0..<count {
            let prev = pts[(i + count - 1) % count]
            let curr = pts[i]
            let next = pts[(i + 1) % count]
            
            let v1 = CGPoint(x: prev.x - curr.x, y: prev.y - curr.y)
            let v2 = CGPoint(x: next.x - curr.x, y: next.y - curr.y)
            
            let len1 = hypot(v1.x, v1.y)
            let len2 = hypot(v2.x, v2.y)
            
            guard len1 > 0.001 && len2 > 0.001 else { continue }
            
            let effectiveR = min(r, min(len1 / 2.0, len2 / 2.0))
            
            let p1 = CGPoint(x: curr.x + (v1.x / len1) * effectiveR, y: curr.y + (v1.y / len1) * effectiveR)
            let p2 = CGPoint(x: curr.x + (v2.x / len2) * effectiveR, y: curr.y + (v2.y / len2) * effectiveR)
            
            if i == 0 {
                newPath.move(to: p1)
            } else {
                newPath.addLine(to: p1)
            }
            newPath.addQuadCurve(to: p2, control: curr)
        }
        newPath.closeSubpath()
        return newPath
    }
    
    private static func applyTrimPaths(_ path: CGPath, start: Double, end: Double, offset: Double) -> CGPath {
        let clampedStart = max(0.0, min(1.0, start))
        let clampedEnd = max(0.0, min(1.0, end))
        guard clampedStart > 0.0 || clampedEnd < 1.0 else { return path }
        
        let pts = extractPoints(from: path)
        guard pts.count > 1 else { return path }
        
        var totalLength: CGFloat = 0
        var segLengths = [CGFloat]()
        for i in 0..<(pts.count - 1) {
            let len = hypot(pts[i+1].x - pts[i].x, pts[i+1].y - pts[i].y)
            segLengths.append(len)
            totalLength += len
        }
        guard totalLength > 0 else { return path }
        
        let startDist = CGFloat(fmod(clampedStart + offset, 1.0)) * totalLength
        let endDist = CGFloat(fmod(clampedEnd + offset, 1.0)) * totalLength
        let targetStart = min(startDist, endDist)
        let targetEnd = max(startDist, endDist)
        
        let trimmedPath = CGMutablePath()
        var currentDist: CGFloat = 0
        var started = false
        
        for i in 0..<(pts.count - 1) {
            let p1 = pts[i]
            let p2 = pts[i+1]
            let len = segLengths[i]
            let nextDist = currentDist + len
            
            if nextDist >= targetStart && currentDist <= targetEnd {
                let t1 = max(0.0, (targetStart - currentDist) / max(0.001, len))
                let t2 = min(1.0, (targetEnd - currentDist) / max(0.001, len))
                
                let ptStart = CGPoint(x: p1.x + (p2.x - p1.x) * t1, y: p1.y + (p2.y - p1.y) * t1)
                let ptEnd = CGPoint(x: p1.x + (p2.x - p1.x) * t2, y: p1.y + (p2.y - p1.y) * t2)
                
                if !started {
                    trimmedPath.move(to: ptStart)
                    started = true
                }
                trimmedPath.addLine(to: ptEnd)
            }
            currentDist = nextDist
        }
        return trimmedPath
    }
}
