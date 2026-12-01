import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class CaptionParserTests: XCTestCase {
    func testParsesWebVTTTimestampsAndSpeakers() throws {
        let transcript = try CaptionParser().parse(text: BundledLessonFactory.sampleWebVTT())
        XCTAssertEqual(transcript.cues.count, 2)
        XCTAssertEqual(transcript.cues[0].speaker, "Jonas")
        XCTAssertEqual(transcript.cues[0].time.start, 0, accuracy: 0.01)
        XCTAssertEqual(transcript.cues[0].time.end ?? 0, 4.4, accuracy: 0.01)
        XCTAssertTrue(transcript.cues[1].text.contains("Mir geht es gut"))
    }

    func testParsesSRTWithCommaDecimals() throws {
        let transcript = try CaptionParser().parseFile(named: "dialog.srt", contents: BundledLessonFactory.sampleSRT())
        XCTAssertEqual(transcript.cues.count, 2)
        XCTAssertEqual(transcript.cues[0].time.start, 9.2, accuracy: 0.01)
        XCTAssertEqual(transcript.cues[1].speaker, "Mira")
    }

    func testPastedTranscriptSplitsSentences() throws {
        let text = "Guten Morgen. Wie geht es dir? Mir geht es gut."
        let transcript = try CaptionParser().parse(text: text)
        XCTAssertEqual(transcript.cues.count, 3)
        XCTAssertEqual(transcript.source, .pastedTranscript)
        XCTAssertGreaterThan(transcript.cues[1].time.start, transcript.cues[0].time.start)
    }

    func testEmptyInputThrows() {
        XCTAssertThrowsError(try CaptionParser().parse(text: "   ")) { error in
            XCTAssertEqual(error as? CaptionParserError, .emptyInput)
        }
    }
}
