import Foundation

@MainActor
final class KeyframeClipboard {
    static let shared = KeyframeClipboard()
    
    var copiedInterpolation: Interpolation = .smooth
    var copiedInHandle: CGPoint? = nil
    var copiedOutHandle: CGPoint? = nil
    
    private init() {}

    func copyCurve<T>(from keyframe: Keyframe<T>) {
        copiedInterpolation = keyframe.interpolationOut
        copiedInHandle = keyframe.inHandle
        copiedOutHandle = keyframe.outHandle
    }

    func pasteCurve<T>(to keyframe: inout Keyframe<T>) {
        keyframe.interpolationOut = copiedInterpolation
        keyframe.inHandle = copiedInHandle
        keyframe.outHandle = copiedOutHandle
    }
}
