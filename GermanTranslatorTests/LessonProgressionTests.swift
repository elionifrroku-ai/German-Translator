import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class LessonProgressionTests: XCTestCase {
    func testBundledLessonHasPlayableOfflineExcerpts() {
        let lesson = BundledLessonFactory.make()
        XCTAssertTrue(lesson.isBundled)
        XCTAssertEqual(lesson.excerpts.count, 10)
        XCTAssertFalse(lesson.excerpts.contains { $0.turns.isEmpty })
        XCTAssertFalse(lesson.excerpts.contains { $0.question.promptGerman.isEmpty })
        XCTAssertTrue(lesson.excerpts.allSatisfy { $0.tutorPrompts.count >= 2 })
        XCTAssertTrue(lesson.excerpts.allSatisfy { $0.levelIsEstimate })
    }

    func testGeneratorSplitsTranscriptAndPreservesTimestamps() throws {
        let transcript = try CaptionParser().parse(text: BundledLessonFactory.sampleWebVTT())
        let lesson = LessonGenerator().generateLesson(
            title: "Test",
            topic: "Begrüßung",
            transcript: transcript,
            source: .captions
        )
        XCTAssertFalse(lesson.excerpts.isEmpty)
        XCTAssertEqual(lesson.excerpts.first?.time?.start ?? -1, 0, accuracy: 0.01)
        XCTAssertEqual(lesson.excerpts.first?.turns.first?.time?.end ?? 0, 4.4, accuracy: 0.01)
        XCTAssertFalse(lesson.excerpts.first?.albanianText.isEmpty ?? true)
    }

    func testPracticeFlowGoesListenTranslationQuestionTutor() {
        let flow = PracticeFlow()
        XCTAssertEqual(flow.advanceStep(.listen), .translation)
        XCTAssertEqual(flow.advanceStep(.translation), .comprehension)
        XCTAssertEqual(flow.advanceStep(.comprehension), .tutor)
        XCTAssertEqual(flow.advanceStep(.tutor), .complete)
    }

    func testTutorReturnsTwoOrThreeTurns() {
        let excerpt = BundledLessonFactory.make().excerpts[0]
        let tutor = DeterministicTutor()
        let first = tutor.nextTutorQuestion(from: excerpt, turnIndex: 0, previousAnswer: "Guten Morgen")
        let second = tutor.nextTutorQuestion(from: excerpt, turnIndex: 1, previousAnswer: "Guten Morgen")
        let third = tutor.nextTutorQuestion(from: excerpt, turnIndex: 2, previousAnswer: "Guten Morgen")
        XCTAssertFalse(first.germanQuestion.isEmpty)
        XCTAssertFalse(second.germanQuestion.isEmpty)
        XCTAssertFalse(third.germanQuestion.isEmpty)
        XCTAssertEqual(PracticeFlow().tutorTurnCount(for: excerpt), 3)
    }

    func testTypedAnswerFeedbackIncludesAlbanianAndGermanExample() {
        let excerpt = BundledLessonFactory.make().excerpts[0]
        let feedback = DeterministicTutor().feedback(
            answer: "Guten Morgen Mira",
            expectedKeywords: excerpt.question.expectedKeywords,
            sampleAnswer: excerpt.question.sampleAnswerGerman,
            prompt: excerpt.question.promptGerman
        )
        XCTAssertEqual(feedback.verdict, .correct)
        XCTAssertFalse(feedback.albanianExplanation.isEmpty)
        XCTAssertFalse(feedback.germanExample.isEmpty)
    }
}
