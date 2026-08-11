import Foundation
import Testing
@testable import PalmierPro

@Suite("WhisperCPPTranscriber")
struct WhisperCPPTranscriberTests {
    @Test func parsesWhisperJSONSegmentsAsWords() throws {
        let json = """
        {
          "result": { "language": "en" },
          "transcription": [
            {
              "text": " Hello",
              "offsets": { "from": 1000, "to": 1400 }
            },
            {
              "text": " world",
              "offsets": { "from": 1400, "to": 2100 }
            }
          ]
        }
        """

        let result = try WhisperCPPTranscriber.parseResult(Data(json.utf8))

        #expect(result.language == "en")
        #expect(result.text == "Hello world")
        #expect(result.segments.count == 2)
        #expect(result.words.map(\.text) == ["Hello", "world"])
        #expect(result.words.map(\.start) == [1.0, 1.4])
        #expect(result.words.map(\.end) == [1.4, 2.1])
    }

    @Test func parsesTokenWordTimestampsWhenPresent() throws {
        let json = """
        {
          "language": "en",
          "transcription": [
            {
              "text": "Hello world",
              "offsets": { "from": 1000, "to": 2100 },
              "tokens": [
                { "text": " Hello", "offsets": { "from": 1000, "to": 1400 } },
                { "text": " world", "offsets": { "from": 1400, "to": 2100 } }
              ]
            }
          ]
        }
        """

        let result = try WhisperCPPTranscriber.parseResult(Data(json.utf8))

        #expect(result.segments.map(\.text) == ["Hello world"])
        #expect(result.words.map(\.text) == ["Hello", "world"])
        #expect(result.words.map(\.start) == [1.0, 1.4])
        #expect(result.words.map(\.end) == [1.4, 2.1])
    }
}