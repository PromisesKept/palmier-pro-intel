import Foundation

extension Notification.Name {
    static let googleAIAPIKeyChanged = Notification.Name("googleAIAPIKeyChanged")
}

enum GoogleAIKeychain {
    private static let account = "google-ai-api-key"

    static func save(_ key: String) {
        KeychainStore.save(key, account: account)
        NotificationCenter.default.post(name: .googleAIAPIKeyChanged, object: nil)
    }

    static func load() -> String? {
        #if DEBUG
        if let env = ProcessInfo.processInfo.environment["GEMINI_API_KEY"]?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !env.isEmpty {
            return env
        }
        if let env = ProcessInfo.processInfo.environment["GOOGLE_AI_API_KEY"]?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !env.isEmpty {
            return env
        }
        #endif
        return KeychainStore.load(account: account)
    }

    static func delete() {
        KeychainStore.delete(account: account)
        NotificationCenter.default.post(name: .googleAIAPIKeyChanged, object: nil)
    }
}

/// Agent client for Google AI Studio (Gemini 2.0 Flash / Gemini 1.5 Pro) via OpenAI-compatible endpoint
struct GoogleAIClient: AgentClient {
    let apiKey: String
    let modelName: String
    var maxTokens: Int = 8192

    private static let endpoint = URL(string: "https://generativelanguage.googleapis.com/v1beta/openai/v1/chat/completions")!

    init(apiKey: String, modelName: String = "gemini-2.0-flash") {
        self.apiKey = apiKey
        self.modelName = modelName
    }

    func stream(
        system: String,
        tools: [AgentToolSchema],
        messages: [AgentRequestMessage],
        context: AgentRequestContext
    ) -> AsyncThrowingStream<AgentStreamEvent, Error> {
        makeAgentStream { continuation in
            try await run(system: system, tools: tools, messages: messages, continuation: continuation)
        }
    }

    private func run(
        system: String,
        tools: [AgentToolSchema],
        messages: [AgentRequestMessage],
        continuation: AsyncThrowingStream<AgentStreamEvent, Error>.Continuation
    ) async throws {
        guard !apiKey.isEmpty else { throw AgentServiceError.upstream("Missing Google AI API key") }

        let reqBody = OpenAIRequestBody.build(
            model: AgentModel.terra,
            reasoningEffort: .medium,
            system: system,
            tools: tools,
            messages: messages
        )

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONSerialization.data(withJSONObject: reqBody)

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            var errBody = ""
            for try await line in bytes.lines { errBody += line + "\n" }
            throw AgentServiceError.upstream("GoogleAIClient HTTP error \(http.statusCode)")
        }

        try await AgentProvider.openAI.parseSSE(bytes: bytes, continuation: continuation)
    }
}
