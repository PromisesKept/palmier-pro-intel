import CoreGraphics
import Foundation
import Testing

@testable import PalmierPro

@Suite("Intel visual model installation runtime", .serialized)
struct IntelVisualModelInstallRuntimeTests {
    private static let environment = ProcessInfo.processInfo.environment
    private static let archiveDirectory = environment["SIGLIP2_ARCHIVE_DIR"]
    private static let isolatedHome = environment["PALMIER_TEST_HOME"]
    private static let canRun = PlatformArchitecture.current == .x86_64
        && archiveDirectory != nil
        && isolatedHome != nil

    @Test(.enabled(if: canRun))
    func installsCompilesAndRunsTheHostedModelThroughTheProductionLoader() async throws {
        let archiveDirectory = try #require(Self.archiveDirectory)
        let isolatedHome = try #require(Self.isolatedHome)
        let modelsPath = ModelDownloader.modelsDir.standardizedFileURL.path
        #expect(modelsPath.hasPrefix(URL(fileURLWithPath: isolatedHome).standardizedFileURL.path))
        guard modelsPath.hasPrefix(URL(fileURLWithPath: isolatedHome).standardizedFileURL.path) else {
            return
        }

        let installDirectory = ModelDownloader.installDir(for: SearchIndexConfig.manifest)
        defer { try? FileManager.default.removeItem(at: installDirectory) }
        let installed = try await ModelDownloader().install(
            manifest: SearchIndexConfig.manifest,
            baseURL: URL(fileURLWithPath: archiveDirectory, isDirectory: true)
        )
        let tokenizer = try await TextTokenizer(
            tokenizerFolder: installed.tokenizerFolder,
            contextLength: installed.spec.contextLength
        )
        let embedder = try VisualEmbedder(
            imageEncoderURL: installed.imageEncoderURL,
            textEncoderURL: installed.textEncoderURL,
            tokenizer: tokenizer,
            spec: installed.spec
        )

        let textEmbedding = try embedder.encode(text: "a plain solid red image")
        let image = try #require(Self.redImage())
        let imageEmbedding = try embedder.encode(image: image)
        #expect(textEmbedding.count == SearchIndexConfig.manifest.embeddingDim)
        #expect(imageEmbedding.count == SearchIndexConfig.manifest.embeddingDim)
        #expect(textEmbedding.allSatisfy { $0.isFinite })
        #expect(imageEmbedding.allSatisfy { $0.isFinite })
    }

    private static func redImage() -> CGImage? {
        let size = 64
        guard let context = CGContext(
            data: nil,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.setFillColor(CGColor(red: 0.86, green: 0.12, blue: 0.12, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: size, height: size))
        return context.makeImage()
    }
}
