import Foundation
import Testing
@testable import PalmierPro

@Suite("WhisperServerTranscriber")
struct WhisperServerTranscriberTests {
    @Test func parsesVerboseJSONSegmentsAndWords() throws {
        let json = """
        {
          "task": "transcribe",
          "language": "en",
          "duration": 2.1,
          "text": "Hello world.",
          "segments": [
            { "id": 0, "start": 0.0, "end": 2.1, "text": "Hello world." }
          ],
          "words": [
            { "word": "Hello", "start": 0.0, "end": 0.7 },
            { "word": "world.", "start": 0.7, "end": 2.1 }
          ]
        }
        """

        let result = try WhisperServerTranscriber.parseResult(Data(json.utf8))

        #expect(result.language == "en")
        #expect(result.text == "Hello world.")
        #expect(result.segments.map(\.text) == ["Hello world."])
        #expect(result.words.map(\.text) == ["Hello", "world."])
        #expect(result.words.map(\.start) == [0.0, 0.7])
        #expect(result.words.map(\.end) == [0.7, 2.1])
    }

    @Test func segmentOnlyResponsesApproximateWordTimings() throws {
        let json = """
        {
          "text": "Segment only.",
          "segments": [
            { "start": 1.0, "end": 3.0, "text": "Segment only." }
          ]
        }
        """

        let result = try WhisperServerTranscriber.parseResult(Data(json.utf8))

        #expect(result.text == "Segment only.")
        #expect(result.segments.map(\.start) == [1.0])
    #expect(result.words.map(\.text) == ["Segment", "only."])
    #expect(result.words.first?.start == 1.0)
    #expect(result.words.last?.end == 3.0)
    }
}