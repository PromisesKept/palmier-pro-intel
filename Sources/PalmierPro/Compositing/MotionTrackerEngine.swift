import AVFoundation
import CoreGraphics
import Foundation
import Vision

public enum MotionTrackingMode: String, Codable, Sendable, CaseIterable {
    case point
    case object
    case planar
    case stabilize
}

public struct MotionTrackPoint: Codable, Sendable, Equatable {
    public var timeSeconds: Double
    public var frameIndex: Int
    public var center: CGPoint
    public var size: CGSize
    public var confidence: Float

    public init(
        timeSeconds: Double,
        frameIndex: Int,
        center: CGPoint,
        size: CGSize,
        confidence: Float
    ) {
        self.timeSeconds = timeSeconds
        self.frameIndex = frameIndex
        self.center = center
        self.size = size
        self.confidence = confidence
    }
}

public struct MotionTrackingData: Codable, Sendable, Equatable {
    public var id: UUID
    public var mode: MotionTrackingMode
    public var points: [MotionTrackPoint]
    public var attachPosition: Bool
    public var attachScale: Bool
    public var attachRotation: Bool
    public var offset: CGPoint

    public init(
        id: UUID = UUID(),
        mode: MotionTrackingMode = .object,
        points: [MotionTrackPoint] = [],
        attachPosition: Bool = true,
        attachScale: Bool = true,
        attachRotation: Bool = false,
        offset: CGPoint = .zero
    ) {
        self.id = id
        self.mode = mode
        self.points = points
        self.attachPosition = attachPosition
        self.attachScale = attachScale
        self.attachRotation = attachRotation
        self.offset = offset
    }
}

public enum MotionTrackerEngine {
    /// Track an object bounding box across a video asset using Apple Vision framework
    public static func trackObject(
        assetURL: URL,
        initialBox: CGRect,
        timeRange: CMTimeRange? = nil,
        mode: MotionTrackingMode = .object
    ) async throws -> MotionTrackingData {
        return try await Task.detached(priority: .userInitiated) {
            let asset = AVURLAsset(url: assetURL)
            let videoTrack = try await asset.loadTracks(withMediaType: .video).first
            guard let videoTrack else {
                throw NSError(domain: "MotionTrackerEngine", code: -1, userInfo: [NSLocalizedDescriptionKey: "No video track found"])
            }

            let reader = try AVAssetReader(asset: asset)
            if let range = timeRange {
                reader.timeRange = range
            }

            let outputSettings: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            let trackOutput = AVAssetReaderTrackOutput(track: videoTrack, outputSettings: outputSettings)
            reader.add(trackOutput)
            reader.startReading()

            var points: [MotionTrackPoint] = []
            let sequenceHandler = VNSequenceRequestHandler()
            var currentObservation: VNDetectedObjectObservation = VNDetectedObjectObservation(boundingBox: initialBox)
            var frameIdx = 0

            let fps = try await videoTrack.load(.nominalFrameRate)
            let frameDuration = fps > 0 ? 1.0 / Double(fps) : 1.0 / 30.0

            while let sampleBuffer = trackOutput.copyNextSampleBuffer() {
                guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { continue }
                let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
                let timeSec = CMTimeGetSeconds(pts)

                if frameIdx == 0 {
                    points.append(MotionTrackPoint(
                        timeSeconds: timeSec,
                        frameIndex: frameIdx,
                        center: CGPoint(x: initialBox.midX, y: initialBox.midY),
                        size: initialBox.size,
                        confidence: 1.0
                    ))
                } else {
                    let request = VNTrackObjectRequest(detectedObjectObservation: currentObservation)
                    request.trackingLevel = .accurate
                    
                    try sequenceHandler.perform([request], on: imageBuffer, orientation: .up)
                    
                    if let newObservation = request.results?.first as? VNDetectedObjectObservation {
                        currentObservation = newObservation
                        let box = newObservation.boundingBox
                        points.append(MotionTrackPoint(
                            timeSeconds: timeSec,
                            frameIndex: frameIdx,
                            center: CGPoint(x: box.midX, y: box.midY),
                            size: box.size,
                            confidence: newObservation.confidence
                        ))
                    }
                }
                frameIdx += 1
            }

            return MotionTrackingData(
                mode: mode,
                points: points,
                attachPosition: true,
                attachScale: true,
                attachRotation: false
            )
        }.value
    }

    /// Computes inverse transformation keyframe offsets for camera stabilization
    public static func computeStabilizationTransforms(
        points: [MotionTrackPoint],
        referenceCenter: CGPoint = CGPoint(x: 0.5, y: 0.5)
    ) -> [Int: (dx: CGFloat, dy: CGFloat)] {
        var offsets: [Int: (dx: CGFloat, dy: CGFloat)] = [:]
        for pt in points {
            let dx = referenceCenter.x - pt.center.x
            let dy = referenceCenter.y - pt.center.y
            offsets[pt.frameIndex] = (dx, dy)
        }
        return offsets
    }
}
