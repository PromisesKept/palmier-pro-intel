import Foundation

enum WhisperCPPTranscriber {
    private static let executableEnvironmentKey = "WHISPER_CPP_BINARY"
    private static let modelEnvironmentKey = "WHISPER_CPP_MODEL"

    static func isAvailable() -> Bool {
        findExecutableURL() != nil && findModelURL() != nil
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
        let language = preferredLocale.flatMap { CloudTranscription.languageIdentifier($0) }
        let result = try await transcribe(wavURL: wavURL, language: language)
        return result.offsetting(by: range?.lowerBound ?? 0)
    }

    static func transcribe(wavURL: URL, language: String?) async throws -> TranscriptionResult {
        guard let executableURL = findExecutableURL() else {
            throw TranscriptionError.unavailable("Whisper.cpp executable not found. Set WHISPER_CPP_BINARY or install whisper-cli.")
        }
        guard let modelURL = findModelURL() else {
            throw TranscriptionError.unavailable("Whisper.cpp model not found. Set WHISPER_CPP_MODEL to a ggml model file.")
        }

        return try await Task.detached(priority: .userInitiated) {
            let outputBase = FileManager.default.temporaryDirectory
                .appendingPathComponent("palmier-whisper-\(UUID().uuidString)")
            let outputJSON = outputBase.appendingPathExtension("json")
            defer { try? FileManager.default.removeItem(at: outputJSON) }

            let process = Process()
            process.executableURL = executableURL
            var args = [
                "-m", modelURL.path,
                "-f", wavURL.path,
                "-oj",
                "-of", outputBase.path,
                "-ml", "1",
                "-sow",
            ]
            if let language, !language.isEmpty {
                args.append(contentsOf: ["-l", language])
            }
            process.arguments = args
            let errPipe = Pipe()
            process.standardError = errPipe

            try process.run()
            process.waitUntilExit()

            guard process.terminationStatus == 0 else {
                let data = errPipe.fileHandleForReading.readDataToEndOfFile()
                let message = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
                    ?? "Unknown whisper.cpp error"
                throw TranscriptionError.analysisFailed("whisper.cpp failed (\(process.terminationStatus)): \(message)")
            }
            guard FileManager.default.fileExists(atPath: outputJSON.path) else {
                throw TranscriptionError.analysisFailed("whisper.cpp did not write JSON output.")
            }
            let data = try Data(contentsOf: outputJSON)
            return try parseResult(data)
        }.value
    }

    static func parseResult(_ data: Data) throws -> TranscriptionResult {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw TranscriptionError.decodeFailed
        }
        let language = (root["result"] as? [String: Any])?["language"] as? String
            ?? root["language"] as? String
        let rawSegments = root["transcription"] as? [[String: Any]] ?? []
        var segments: [TranscriptionSegment] = []
        var words: [TranscriptionWord] = []

        for item in rawSegments {
            let text = (item["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let span = timeSpan(in: item)
            if !text.isEmpty, let span {
                segments.append(TranscriptionSegment(text: text, start: span.start, end: span.end))
            }

            let tokenWords = wordsFromTokens(item["tokens"] as? [[String: Any]])
            if !tokenWords.isEmpty {
                words.append(contentsOf: tokenWords)
            } else if !text.isEmpty, let span, isSingleWord(text) {
                words.append(TranscriptionWord(text: text, start: span.start, end: span.end))
            }
        }

        let text = segments.map(\.text).joined(separator: " ")
        return TranscriptionResult(text: text, language: language, words: words, segments: segments)
    }

    private static func wordsFromTokens(_ tokens: [[String: Any]]?) -> [TranscriptionWord] {
        guard let tokens else { return [] }
        return tokens.compactMap { token in
            let text = (token["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, let span = timeSpan(in: token) else { return nil }
            return TranscriptionWord(text: text, start: span.start, end: span.end)
        }
    }

    private static func timeSpan(in object: [String: Any]) -> (start: Double, end: Double)? {
        if let offsets = object["offsets"] as? [String: Any],
           let start = milliseconds(offsets["from"]),
           let end = milliseconds(offsets["to"]) {
            return (start, end)
        }
        if let timestamps = object["timestamps"] as? [String: Any],
           let start = timestampSeconds(timestamps["from"]),
           let end = timestampSeconds(timestamps["to"]) {
            return (start, end)
        }
        if let start = seconds(object["start"]), let end = seconds(object["end"]) {
            return (start, end)
        }
        return nil
    }

    private static func milliseconds(_ value: Any?) -> Double? {
        guard let number = seconds(value) else { return nil }
        return number / 1000
    }

    private static func seconds(_ value: Any?) -> Double? {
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

    private static func timestampSeconds(_ value: Any?) -> Double? {
        guard let string = value as? String else { return seconds(value) }
        let parts = string.replacingOccurrences(of: ",", with: ".").split(separator: ":")
        guard parts.count == 3,
              let hours = Double(parts[0]),
              let minutes = Double(parts[1]),
              let seconds = Double(parts[2]) else { return nil }
        return hours * 3600 + minutes * 60 + seconds
    }

    private static func isSingleWord(_ text: String) -> Bool {
        !text.contains { $0.isWhitespace || $0.isNewline }
    }

    private static func findExecutableURL() -> URL? {
        let candidates = environmentURL(executableEnvironmentKey).map { [$0] } ?? []
        let defaults = [
            "/opt/homebrew/bin/whisper-cli",
            "/usr/local/bin/whisper-cli",
            "/usr/bin/whisper-cli",
            "\(FileManager.default.currentDirectoryPath)/.build/whisper.cpp/build/bin/whisper-cli",
            "\(FileManager.default.currentDirectoryPath)/Vendor/whisper.cpp/build/bin/whisper-cli",
        ].map(URL.init(fileURLWithPath:))
        return (candidates + defaults).first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }

    private static func findModelURL() -> URL? {
        if let env = environmentURL(modelEnvironmentKey), FileManager.default.fileExists(atPath: env.path) {
            return env
        }
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PalmierPro/Models/Whisper", isDirectory: true)
        let home = FileManager.default.homeDirectoryForCurrentUser
        let candidates = [
            support?.appendingPathComponent("ggml-large-v3-turbo.bin"),
            support?.appendingPathComponent("ggml-small.bin"),
            support?.appendingPathComponent("ggml-base.bin"),
            home.appendingPathComponent(".cache/whisper.cpp/ggml-large-v3-turbo.bin"),
            home.appendingPathComponent(".cache/whisper.cpp/ggml-small.bin"),
            home.appendingPathComponent(".cache/whisper.cpp/ggml-base.bin"),
        ].compactMap { $0 }
        return candidates.first { FileManager.default.fileExists(atPath: $0.path) }
    }

    private static func environmentURL(_ key: String) -> URL? {
        guard let value = ProcessInfo.processInfo.environment[key]?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty else { return nil }
        let expanded = (value as NSString).expandingTildeInPath
        return URL(fileURLWithPath: expanded)
    }
}