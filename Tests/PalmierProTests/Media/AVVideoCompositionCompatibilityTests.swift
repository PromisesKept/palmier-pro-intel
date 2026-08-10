import AVFoundation
import Testing

@testable import PalmierPro

@Suite("macOS 15 video composition compatibility")
struct AVVideoCompositionCompatibilityTests {
    @Test @concurrent
    func trimExtractorProducesPlayableRequestedRange() async throws {
        let sourceURL = try await FixtureVideo.write(
            scenes: [.init(rgb: (32, 64, 128), seconds: 1)],
            fps: 30
        )
        defer { try? FileManager.default.removeItem(at: sourceURL) }
        let trim = TrimmedSource(
            sourceURL: sourceURL,
            trimStartFrame: 5,
            trimEndFrame: 5,
            sourceFramesConsumed: 20,
            fps: 30
        )

        let outputURL = try await VideoTrimExtractor.extract(trim)
        defer { try? FileManager.default.removeItem(at: outputURL) }

        let asset = AVURLAsset(url: outputURL)
        let duration = try await asset.load(.duration)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        let frameRate = try await #require(tracks.first).load(.nominalFrameRate)
        #expect(abs(duration.seconds - trim.durationSeconds) < 0.2)
        #expect(tracks.count == 1)
        #expect(abs(frameRate - 30) < 0.1)
    }

    @Test @concurrent
    func exportRejectsCancellationBeforeStartingAVFoundationWork() async throws {
        let sourceURL = try await FixtureVideo.write(
            scenes: [.init(rgb: (32, 64, 128), seconds: 0.2)]
        )
        defer { try? FileManager.default.removeItem(at: sourceURL) }
        let outputURL = FileIO.temporaryFileURL(pathExtension: "mp4")
        let gate = ExportCancellationGate()
        let task = Task {
            await gate.waitForRelease()
            let asset = AVURLAsset(url: sourceURL)
            let session = try #require(AVAssetExportSession(
                asset: asset,
                presetName: AVAssetExportPresetHighestQuality
            ))
            try await session.exportCompatible(to: outputURL, as: .mp4)
        }

        await gate.waitUntilEntered()
        task.cancel()
        await gate.release()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(!FileManager.default.fileExists(atPath: outputURL.path))
    }
}

private actor ExportCancellationGate {
    private var entered = false
    private var enteredContinuation: CheckedContinuation<Void, Never>?
    private var releaseContinuation: CheckedContinuation<Void, Never>?

    func waitForRelease() async {
        entered = true
        enteredContinuation?.resume()
        enteredContinuation = nil
        await withCheckedContinuation { releaseContinuation = $0 }
    }

    func waitUntilEntered() async {
        guard !entered else { return }
        await withCheckedContinuation { enteredContinuation = $0 }
    }

    func release() {
        releaseContinuation?.resume()
        releaseContinuation = nil
    }
}
