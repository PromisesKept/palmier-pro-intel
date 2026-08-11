import Testing

@testable import PalmierPro

@Suite("Platform capabilities")
@MainActor
struct PlatformCapabilitiesTests {
    @Test func intelMacOS15KeepsCoreAndCloudFeatures() {
        let capabilities = PlatformCapabilities.intelMacOS15Contract

        #expect(capabilities.support(for: .coreEditing) == .available)
        #expect(capabilities.support(for: .agentEditing) == .available)
        #expect(capabilities.support(for: .cloudGeneration) == .available)
        #expect(capabilities.support(for: .cloudTranscription) == .available)
        #expect(capabilities.support(for: .whisperServerTranscription) == .requiresRuntimeValidation)
        #expect(capabilities.support(for: .whisperCPPTranscription) == .requiresRuntimeValidation)
        #expect(capabilities.support(for: .beatDetection) == .available)
        #expect(capabilities.support(for: .visualSearch) == .requiresRuntimeValidation)
        #expect(capabilities.support(for: .metalRendering) == .requiresRuntimeValidation)
        #expect(capabilities.support(for: .hdrExport) == .requiresRuntimeValidation)
        #expect(VideoCodec.availableCases(
            capabilities: capabilities,
            hdrRuntimeSupported: false
        ) == [.h264, .h265, .prores])
        #expect(VideoCodec.availableCases(
            capabilities: capabilities,
            hdrRuntimeSupported: true
        ) == [.h264, .h265, .prores, .hdr])
    }

    @Test func intelMacOS15RejectsTahoeAndAppleSiliconFeatures() {
        let capabilities = PlatformCapabilities.intelMacOS15Contract

        #expect(capabilities.support(for: .localTranscription) == .unavailable(.requiresMacOS(26)))
        #expect(capabilities.support(for: .mlxWhisperTranscription) == .unavailable(.requiresAppleSilicon))
        #expect(capabilities.support(for: .voiceActivityDetection) == .unavailable(.requiresAppleSilicon))
        #expect(capabilities.support(for: .audioDenoise) == .unavailable(.requiresAppleSilicon))
        #expect(capabilities.support(for: .speakerIdentification) == .unavailable(.requiresAppleSilicon))
    }

    @Test func bundledSpeechRequiresBothAppleSiliconAndBuildTrait() {
        let withoutTrait = PlatformCapabilities(
            architecture: .arm64,
            macOSVersion: PlatformVersion(major: 26),
            includesBundledSpeech: false
        )
        let withTrait = PlatformCapabilities(
            architecture: .arm64,
            macOSVersion: PlatformVersion(major: 26),
            includesBundledSpeech: true
        )

        #expect(withoutTrait.support(for: .audioDenoise) == .unavailable(.notIncludedInBuild))
        #expect(withoutTrait.support(for: .voiceActivityDetection) == .unavailable(.notIncludedInBuild))
        #expect(withTrait.support(for: .audioDenoise) == .available)
        #expect(withTrait.support(for: .voiceActivityDetection) == .available)
        #expect(withTrait.support(for: .speakerIdentification) == .available)
        #expect(withTrait.support(for: .localTranscription) == .available)
    }

    @Test func intelAgentDiscoveryOmitsOnlyUnsupportedLocalMLTools() {
        let names = Set(ToolDefinitions.mcpServer(capabilities: .intelMacOS15Contract).map { $0.name.rawValue })

        #expect(!names.contains(ToolName.denoiseAudio.rawValue))
        #expect(!names.contains(ToolName.removeSilence.rawValue))
        #expect(names.contains(ToolName.getTranscript.rawValue))
        #expect(names.contains(ToolName.removeWords.rawValue))
        #expect(names.contains(ToolName.addCaptions.rawValue))
        #expect(names.contains(ToolName.detectBeats.rawValue))
        #expect(names.contains(ToolName.generateVideo.rawValue))
    }

    @Test func staleClientCannotInvokeUnavailableTool() async {
        let executor = ToolExecutor(
            editor: EditorViewModel(),
            exportQueue: ExportQueue(),
            platformCapabilities: .intelMacOS15Contract
        )

        let result = await executor.execute(name: ToolName.denoiseAudio.rawValue, args: [:], source: "mcp")

        #expect(result.isError)
        guard case .text(let message) = result.content.first else {
            Issue.record("Expected a text error")
            return
        }
        #expect(message.contains("unavailable on this Mac"))
        #expect(message.contains("Apple silicon"))
    }

    @Test func transcriptionProvidersShareThePlatformMatrix() {
        let capabilities = PlatformCapabilities.intelMacOS15Contract

        #expect(TranscriptionProvider.cloud.platformSupport(in: capabilities) == .available)
        #expect(TranscriptionProvider.whisperServer.platformSupport(in: capabilities) == .requiresRuntimeValidation)
        #expect(TranscriptionProvider.whisperCPP.platformSupport(in: capabilities) == .requiresRuntimeValidation)
        #expect(TranscriptionProvider.local.platformSupport(in: capabilities) == .unavailable(.requiresMacOS(26)))
        #expect(TranscriptionProvider.mlxWhisper.platformSupport(in: capabilities) == .unavailable(.requiresAppleSilicon))
    }

    @Test func intelTranscriptionSelectionPrefersWhisperBeforeCloudAndNeverFallsThroughToUnsupportedLocal() {
        let capabilities = PlatformCapabilities.intelMacOS15Contract

        #expect(ToolExecutor.transcriptionProvider(
            capabilities: capabilities,
            whisperServerAvailable: false,
            mlxWhisperAvailable: true,
            whisperCPPAvailable: false,
            cloudAvailable: false
        ) == nil)
        #expect(ToolExecutor.transcriptionProvider(
            capabilities: capabilities,
            whisperServerAvailable: true,
            mlxWhisperAvailable: false,
            whisperCPPAvailable: true,
            cloudAvailable: true
        ) == .whisperServer)
        #expect(ToolExecutor.transcriptionProvider(
            capabilities: capabilities,
            whisperServerAvailable: false,
            mlxWhisperAvailable: false,
            whisperCPPAvailable: true,
            cloudAvailable: true
        ) == .whisperCPP)
        #expect(ToolExecutor.transcriptionProvider(
            capabilities: capabilities,
            whisperServerAvailable: false,
            mlxWhisperAvailable: false,
            whisperCPPAvailable: false,
            cloudAvailable: true
        ) == .cloud)
    }

    @Test func directLocalTranscriptionCallIsRefusedByTheSameCapabilityMatrix() {
        #expect(throws: TranscriptionError.self) {
            try Transcription.requireLocalTranscription(in: .intelMacOS15Contract)
        }
    }
}
