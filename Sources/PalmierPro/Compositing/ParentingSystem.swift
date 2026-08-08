import CoreGraphics
import Foundation

public enum ParentingSystem {
    /// Computes the accumulated world Transform for a clip by traversing parent hierarchy
    public static func computeWorldTransform(for clip: Clip, in timeline: Timeline) -> Transform {
        var currentTransform = clip.transform
        var currentParentId = clip.parentId
        var visitedIds = Set<String>([clip.id])

        while let parentId = currentParentId, !visitedIds.contains(parentId) {
            visitedIds.insert(parentId)
            guard let parentClip = findClip(id: parentId, in: timeline) else { break }

            // Accumulate parent transformation
            currentTransform.centerX += parentClip.transform.centerX
            currentTransform.centerY += parentClip.transform.centerY
            currentTransform.width *= parentClip.transform.width
            currentTransform.height *= parentClip.transform.height
            currentTransform.rotation += parentClip.transform.rotation

            currentParentId = parentClip.parentId
        }

        return currentTransform
    }

    private static func findClip(id: String, in timeline: Timeline) -> Clip? {
        for track in timeline.tracks {
            if let clip = track.clips.first(where: { $0.id == id }) {
                return clip
            }
        }
        return nil
    }
}
