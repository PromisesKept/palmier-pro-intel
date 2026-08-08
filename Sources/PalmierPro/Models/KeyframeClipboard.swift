import Foundation

@MainActor
public final class KeyframeClipboard {
    public static let shared = KeyframeClipboard()
    
    public var copiedInterpolation: Interpolation = .smooth
    public var copiedInHandle: CGPoint? = nil
    public var copiedOutHandle: CGPoint? = nil
    
    private init() {}

    public func copyCurve<T>(from keyframe: Keyframe<T>) {
        copiedInterpolation = keyframe.interpolationOut
        copiedInHandle = keyframe.inHandle
        copiedOutHandle = keyframe.outHandle
    }

    public func pasteCurve<T>(to keyframe: inout Keyframe<T>) {
        keyframe.interpolationOut = copiedInterpolation
        keyframe.inHandle = copiedInHandle
        keyframe.outHandle = copiedOutHandle
    }
}
