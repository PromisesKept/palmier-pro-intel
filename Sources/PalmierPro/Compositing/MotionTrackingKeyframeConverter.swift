import CoreGraphics
import Foundation

enum MotionTrackingKeyframeConverter {
    /// Generates keyframe tracks on clip to match motion tracking data
    static func applyTracking(
        trackingData: MotionTrackingData,
        to clip: inout Clip,
        fps: Double = 30.0
    ) {
        guard let firstPoint = trackingData.points.first else { return }
        let initialCenter = firstPoint.center
        let initialSize = firstPoint.size

        var posKeyframes: [Keyframe<AnimPair>] = []
        var scaleKeyframes: [Keyframe<AnimPair>] = []

        for pt in trackingData.points {
            let offsetFrame = Int((pt.timeSeconds * fps).rounded())

            if trackingData.attachPosition {
                // Delta from initial center position
                let dx = pt.center.x - initialCenter.x + trackingData.offset.x
                let dy = pt.center.y - initialCenter.y + trackingData.offset.y
                let pos = AnimPair(a: clip.transform.centerX + dx, b: clip.transform.centerY + dy)
                posKeyframes.append(Keyframe(frame: offsetFrame, value: pos))
            }

            if trackingData.attachScale, initialSize.width > 0, initialSize.height > 0 {
                let scaleX = clip.transform.scaleX * (pt.size.width / initialSize.width)
                let scaleY = clip.transform.scaleY * (pt.size.height / initialSize.height)
                let scale = AnimPair(a: scaleX, b: scaleY)
                scaleKeyframes.append(Keyframe(frame: offsetFrame, value: scale))
            }
        }

        if trackingData.attachPosition && !posKeyframes.isEmpty {
            clip.positionTrack = KeyframeTrack(keyframes: posKeyframes)
        }
        if trackingData.attachScale && !scaleKeyframes.isEmpty {
            clip.scaleTrack = KeyframeTrack(keyframes: scaleKeyframes)
        }
    }

    /// Applies camera stabilization offsets to smooth out video camera shake
    static func applyStabilization(
        trackingData: MotionTrackingData,
        to clip: inout Clip,
        fps: Double = 30.0
    ) {
        guard !trackingData.points.isEmpty else { return }
        let referenceCenter = trackingData.points.first!.center
        let offsets = MotionTrackerEngine.computeStabilizationTransforms(
            points: trackingData.points,
            referenceCenter: referenceCenter
        )

        var posKeyframes: [Keyframe<AnimPair>] = []
        for pt in trackingData.points {
            let offsetFrame = Int((pt.timeSeconds * fps).rounded())
            if let (dx, dy) = offsets[pt.frameIndex] {
                let pos = AnimPair(
                    a: clip.transform.centerX + dx,
                    b: clip.transform.centerY + dy
                )
                posKeyframes.append(Keyframe(frame: offsetFrame, value: pos))
            }
        }

        if !posKeyframes.isEmpty {
            clip.positionTrack = KeyframeTrack(keyframes: posKeyframes)
        }
    }
}
