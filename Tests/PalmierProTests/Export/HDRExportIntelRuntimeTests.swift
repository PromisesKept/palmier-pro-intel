import AVFoundation
import CoreMedia
import CoreVideo
import Testing

@testable import PalmierPro

@Suite("Intel HDR export runtime", .serialized)
@MainActor
struct HDRExportIntelRuntimeTests {
    @Test(.enabled(if: PlatformArchitecture.current == .x86_64))
    func serviceMatchesTheMain10RuntimeProbeWithoutCrashing() async throws {
        let renderSize = CGSize(width: 320, height: 180)
        let support = await HDRVideoExporter.runtimeSupport(renderSize: renderSize)
        let sourceURL = try await ImageVideoGenerator.blackVideo(size: renderSize)
        defer { try? FileManager.default.removeItem(at: sourceURL) }

        let mediaRef = "intel-hdr-fixture"
        var manifest = MediaManifest()
        manifest.entries = [MediaManifestEntry(
            id: mediaRef,
            name: "Intel HDR fixture",
            type: .video,
            source: .external(absolutePath: sourceURL.path),
            duration: 5
        )]
        let resolver = MediaResolver(manifest: { manifest }, projectURL: { nil })
        let clip = Fixtures.clip(id: "hdr-clip", mediaRef: mediaRef, start: 0, duration: 30)
        var timeline = Fixtures.timeline(tracks: [Fixtures.videoTrack(clips: [clip])])
        timeline.width = Int(renderSize.width)
        timeline.height = Int(renderSize.height)

        let outputURL = FileIO.temporaryFileURL(pathExtension: "mov")
        defer { try? FileManager.default.removeItem(at: outputURL) }
        let service = ExportService()
        await service.export(
            timeline: timeline,
            resolver: resolver,
            format: .hevcHDR,
            resolution: .matchTimeline,
            outputURL: outputURL
        )

        if support.isAvailable {
            #expect(service.error == nil)
            #expect(service.progress == 1)
            #expect(FileManager.default.fileExists(atPath: outputURL.path))
        } else {
            #expect(service.error == "HDR export failed: HEVC Main10 encoding is unavailable on this Mac")
            #expect(service.progress == 0)
            #expect(!FileManager.default.fileExists(atPath: outputURL.path))
        }
    }

    @Test(.enabled(if: PlatformArchitecture.current == .x86_64))
    func lowLevelExporterMatchesTheMain10RuntimeProbe() async throws {
        let renderSize = CGSize(width: 320, height: 180)
        let support = await HDRVideoExporter.runtimeSupport(renderSize: renderSize)
        let sourceURL = try await ImageVideoGenerator.blackVideo(size: renderSize)
        defer { try? FileManager.default.removeItem(at: sourceURL) }

        let mediaRef = "intel-hdr-low-level-fixture"
        var manifest = MediaManifest()
        manifest.entries = [MediaManifestEntry(
            id: mediaRef,
            name: "Intel HDR low-level fixture",
            type: .video,
            source: .external(absolutePath: sourceURL.path),
            duration: 5
        )]
        let resolver = MediaResolver(manifest: { manifest }, projectURL: { nil })
        let clip = Fixtures.clip(id: "hdr-low-level-clip", mediaRef: mediaRef, start: 0, duration: 30)
        var timeline = Fixtures.timeline(tracks: [Fixtures.videoTrack(clips: [clip])])
        timeline.width = Int(renderSize.width)
        timeline.height = Int(renderSize.height)
        let result = try await CompositionBuilder.build(
            timeline: timeline,
            resolveURL: { resolver.resolveURL(for: $0) },
            missingMediaRefs: [],
            renderSize: renderSize
        )
        let inputs = HDRVideoExporter.Inputs(
            composition: result.composition,
            videoComposition: result.videoComposition,
            audioMix: result.audioMix
        )
        let outputURL = FileIO.temporaryFileURL(pathExtension: "mov")
        defer { try? FileManager.default.removeItem(at: outputURL) }

        if support.isAvailable {
            try await HDRVideoExporter.export(inputs, renderSize: renderSize, to: outputURL)
            #expect(FileManager.default.fileExists(atPath: outputURL.path))
        } else {
            await #expect(throws: HDRVideoExporter.HDRExportError.self) {
                try await HDRVideoExporter.export(inputs, renderSize: renderSize, to: outputURL)
            }
        }
    }
}
