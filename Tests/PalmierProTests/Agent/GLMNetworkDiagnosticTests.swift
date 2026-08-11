import Foundation
import Testing

@testable import PalmierPro

private let liveGLMDiagnosticAPIKey = ProcessInfo.processInfo.environment["GLM_TEST_API_KEY"]?
    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
private let liveGLMDiagnosticsEnabled =
    ProcessInfo.processInfo.environment["PALMIER_RUN_LIVE_GLM_TESTS"] == "1"
    && !liveGLMDiagnosticAPIKey.isEmpty

@Suite("GLMNetworkDiagnostic", .serialized, .enabled(if: liveGLMDiagnosticsEnabled))
struct GLMNetworkDiagnosticTests {
    @Test func simplePromptConnection() async throws {
        let count = try await eventCount(
            system: "You are a helpful assistant.",
            tools: [],
            message: "hello"
        )
        #expect(count > 0)
    }

    @Test func fullSystemPromptConnection() async throws {
        let count = try await eventCount(
            system: AgentInstructions.serverInstructions,
            tools: [],
            message: "hi"
        )
        #expect(count > 0)
    }

    @Test func fullInAppToolsConnection() async throws {
        let count = try await eventCount(
            system: "You are a video editing assistant.",
            tools: Self.inAppTools,
            message: "hello"
        )
        #expect(count > 0)
    }

    @Test func completeAgentPayloadConnection() async throws {
        let system = await AgentInstructions.serverInstructions
            + AgentInstructions.skillsSection(SkillStore.shared.skillIndex)
        let count = try await eventCount(
            system: system,
            tools: Self.inAppTools,
            message: "hello"
        )
        #expect(count > 0)
    }

    private static var inAppTools: [AnthropicToolSchema] {
        ToolDefinitions.inAppAgent.map {
            AnthropicToolSchema(
                name: $0.name.rawValue,
                description: $0.description,
                inputSchema: $0.inputSchema
            )
        }
    }

    private func eventCount(
        system: String,
        tools: [AnthropicToolSchema],
        message: String
    ) async throws -> Int {
        let client = GLMClient(apiKey: liveGLMDiagnosticAPIKey, modelName: AnthropicModel.defaultGLM.rawValue)
        let stream = client.stream(
            system: system,
            tools: tools,
            messages: [AnthropicMessage(
                role: .user,
                content: [["type": "text", "text": message]]
            )]
        )
        var count = 0
        for try await _ in stream {
            count += 1
        }
        return count
    }
}
