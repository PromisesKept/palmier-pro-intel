import AVFoundation
import Foundation
import Synchronization

private struct AVAssetLegacyExportState {
    var started = false
    var cancelled = false
}

enum AVAssetExportCompatibilityError: LocalizedError {
    case unexpectedStatus(AVAssetExportSession.Status)

    var errorDescription: String? {
        switch self {
        case .unexpectedStatus(let status):
            "Export finished with unexpected status \(status.rawValue)."
        }
    }
}

extension AVAssetExportSession {
    func exportCompatible(
        to outputURL: URL,
        as outputFileType: AVFileType,
        isolation: isolated (any Actor)? = #isolation
    ) async throws {
#if arch(x86_64)
        try Task.checkCancellation()
        self.outputURL = outputURL
        self.outputFileType = outputFileType

        // AVFoundation retains export state; the mutex linearizes cancellation with export start.
        nonisolated(unsafe) let session = self
        let state = Mutex(AVAssetLegacyExportState())
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                let shouldStart = state.withLock { state in
                    guard !state.cancelled else { return false }
                    state.started = true
                    return true
                }
                guard shouldStart else {
                    continuation.resume(throwing: CancellationError())
                    return
                }
                session.exportAsynchronously {
                    switch session.status {
                    case .completed:
                        continuation.resume()
                    case .cancelled:
                        continuation.resume(throwing: CancellationError())
                    case .failed:
                        continuation.resume(throwing: session.error ?? AVAssetExportCompatibilityError.unexpectedStatus(.failed))
                    case .unknown, .waiting, .exporting:
                        continuation.resume(throwing: AVAssetExportCompatibilityError.unexpectedStatus(session.status))
                    @unknown default:
                        continuation.resume(throwing: AVAssetExportCompatibilityError.unexpectedStatus(session.status))
                    }
                }
            }
        } onCancel: {
            let shouldCancel = state.withLock { state in
                guard state.started else {
                    state.cancelled = true
                    return false
                }
                return true
            }
            if shouldCancel { session.cancelExport() }
        }
#else
        try await export(to: outputURL, as: outputFileType)
#endif
    }
}
