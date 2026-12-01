import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class DifficultyAdaptationTests: XCTestCase {
    func testRepeatedDifficultyShortensExcerptsAndEnablesHints() {
        var state = AdaptationState()
        let engine = AdaptationEngine()
        state = engine.record(verdict: .incorrect, in: state)
        state = engine.record(verdict: .incorrect, in: state)
        XCTAssertTrue(state.hintsEnabled)
        XCTAssertTrue(state.replayOffered)
        XCTAssertLessThan(state.excerptLengthBias, 0)
        XCTAssertLessThan(state.difficultyShift, 0)

        let lesson = BundledLessonFactory.make()
        let adapted = LessonGenerator().adaptedExcerpts(lesson.excerpts, adaptation: state)
        XCTAssertGreaterThan(adapted.count, lesson.excerpts.count)
        XCTAssertTrue(adapted.allSatisfy { $0.turns.count <= 2 })
    }

    func testConsistentSuccessIncreasesDifficultyGradually() {
        var state = AdaptationState()
        let engine = AdaptationEngine()
        state = engine.record(verdict: .correct, in: state)
        state = engine.record(verdict: .correct, in: state)
        state = engine.record(verdict: .correct, in: state)
        XCTAssertFalse(state.hintsEnabled)
        XCTAssertGreaterThan(state.excerptLengthBias, 0)
        XCTAssertGreaterThan(state.difficultyShift, 0)

        let excerpts = Array(BundledLessonFactory.make().excerpts.prefix(4))
        let adapted = LessonGenerator().adaptedExcerpts(excerpts, adaptation: state)
        XCTAssertLessThan(adapted.count, excerpts.count)
    }

    func testMissedPhrasesAreRecordedForReview() {
        var library = AppLibrary(snapshot: AppSnapshot(), bundledLesson: BundledLessonFactory.make())
        library.recordMissed(german: "Zum Mitnehmen", albanian: "Për ta marrë me vete")
        library.recordMissed(german: "Zum Mitnehmen", albanian: "Për ta marrë me vete")
        XCTAssertEqual(library.snapshot.missedPhrases.first?.timesMissed, 2)
        XCTAssertEqual(library.snapshot.missedPhrases.first?.german, "Zum Mitnehmen")
    }
}
