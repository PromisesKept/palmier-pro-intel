import Foundation

enum WhisperServerTranscriber {
    private static let defaultEndpoint = "http://localhost:12017/v1/audio/transcriptions"
    private static let endpointKeys = ["WHISPER_SERVER_URL", "WHISPER_SERVER_ENDPOINT"]
    private static let apiKeyKeys = ["WHISPER_SERVER_API_KEY", "WHISPER_SERVER_TOKEN"]

    static func isAvailable() async -> Bool {
        var request = URLRequest(url: endpointURL().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("models"))
        request.timeoutInterval = 2
        if let key = apiKey() {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        }
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return false }
            return (200..<500).contains(http.statusCode)
        } catch {
            return false
        }
    }

    static func transcribeMedia(
        fileURL: URL,
        isVideo: Bool,
        range: ClosedRange<Double>?,
        preferredLocale: Locale?
    ) async throws -> TranscriptionResult {
        let wavURL = try await Transcription.extractAudioTrack(
            from: fileURL,
            range: range,
            fileExtension: "wav"
        )
        defer { try? FileManager.default.removeItem(at: wavURL) }
        let result = try await transcribe(wavURL: wavURL, preferredLocale: preferredLocale)
        return result.offsetting(by: range?.lowerBound ?? 0)
    }

    static func transcribe(wavURL: URL, preferredLocale: Locale?) async throws -> TranscriptionResult {
        let boundary = "----PalmierWhisperServer\(UUID().uuidString)"
        let body = try multipartBody(
            boundary: boundary,
            fields: [
                "response_format": "verbose_json",
                "language": CloudTranscription.languageIdentifier(preferredLocale) ?? "",
            ].filter { !$0.value.isEmpty },
            fileURL: wavURL
        )
        var request = URLRequest(url: endpointURL())
        request.httpMethod = "POST"
        request.timeoutInterval = 600
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        if let key = apiKey() {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw TranscriptionError.analysisFailed("WhisperServer returned a non-HTTP response.")
        }
        guard (200..<300).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw TranscriptionError.analysisFailed("WhisperServer failed (\(http.statusCode)): \(message)")
        }
        return try parseResult(data)
    }

    static func parseResult(_ data: Data) throws -> TranscriptionResult {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw TranscriptionError.decodeFailed
        }
        let text = (root["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let language = root["language"] as? String
        let segments = parseSegments(root["segments"] as? [[String: Any]])
        var words = parseWords(root["words"] as? [[String: Any]])
        if words.isEmpty {
            words = approximateWords(from: segments)
        }

        return TranscriptionResult(text: text, language: language, words: words, segments: segments)
    }

    private static func parseSegments(_ raw: [[String: Any]]?) -> [TranscriptionSegment] {
        raw?.compactMap { item in
            let text = (item["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty,
                  let start = double(item["start"]),
                  let end = double(item["end"]),
                  start < end else { return nil }
            return TranscriptionSegment(text: text, start: start, end: end)
        } ?? []
    }

    private static func parseWords(_ raw: [[String: Any]]?) -> [TranscriptionWord] {
        raw?.compactMap { item in
            let text = (item["word"] as? String ?? item["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty,
                  let start = double(item["start"]),
                  let end = double(item["end"]),
                  start < end else { return nil }
            return TranscriptionWord(text: text, start: start, end: end)
        } ?? []
    }

    private static func approximateWords(from segments: [TranscriptionSegment]) -> [TranscriptionWord] {
        segments.flatMap { segment in
            let parts = segment.text.split(whereSeparator: \.isWhitespace).map(String.init)
            guard !parts.isEmpty, segment.end > segment.start else { return [TranscriptionWord]() }
            let totalWeight = parts.reduce(0) { $0 + max(1, $1.count) }
            var cursor = segment.start
            return parts.enumerated().map { index, word in
                let isLast = index == parts.count - 1
                let weight = Double(max(1, word.count)) / Double(max(1, totalWeight))
                let next = isLast ? segment.end : min(segment.end, cursor + (segment.end - segment.start) * weight)
                defer { cursor = next }
                return TranscriptionWord(text: word, start: cursor, end: max(cursor, next))
            }
        }
    }

    private static func double(_ value: Any?) -> Double? {
        switch value {
        case let number as NSNumber:
            let double = number.doubleValue
            return double.isFinite ? double : nil
        case let string as String:
            return Double(string)
        default:
            return nil
        }
    }

    private static func multipartBody(boundary: String, fields: [String: String], fileURL: URL) throws -> Data {
        var data = Data()
        for (name, value) in fields {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            data.append("\(value)\r\n".data(using: .utf8)!)
        }
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        data.append("Content-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        data.append(try Data(contentsOf: fileURL))
        data.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        return data
    }

    private static func endpointURL() -> URL {
        let value = firstEnvironmentValue(endpointKeys) ?? defaultEndpoint
        return URL(string: value) ?? URL(string: defaultEndpoint)!
    }

    private static func apiKey() -> String? {
        firstEnvironmentValue(apiKeyKeys)
    }

    private static func firstEnvironmentValue(_ keys: [String]) -> String? {
        for key in keys {
            if let value = ProcessInfo.processInfo.environment[key]?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty {
                return value
            }
        }
        return nil
    }
}