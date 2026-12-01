import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class CEFREstimatorTests: XCTestCase {
    func testSimpleGreetingIsA1OrA2() {
        let estimate = CEFREstimator().estimate(text: "Guten Morgen. Wie geht es dir? Mir geht es gut, danke.")
        XCTAssertTrue(estimate.level == .a1 || estimate.level == .a2)
        XCTAssertTrue(estimate.isEstimate)
        XCTAssertTrue(estimate.rationaleAlbanian.contains("Vlerësim"))
    }

    func testComplexGrammarAndIdiomsRaiseLevel() {
        let text = "Das klingt nach einem klugen Plan, obwohl kleine Gespräche oft mehr helfen als lange Listen, während man sich im Alltag sicherer fühlen möchte."
        let estimate = CEFREstimator().estimate(text: text, time: TimeRange(start: 0, end: 8))
        XCTAssertGreaterThanOrEqual(estimate.level, .a2)
        XCTAssertNotNil(estimate.wordsPerMinute)
        XCTAssertGreaterThan(estimate.grammarScore, 0)
    }

    func testLearnerCanOverrideEstimatedLevel() {
        var excerpt = BundledLessonFactory.make().excerpts[0]
        excerpt.learnerOverrideLevel = .b1
        XCTAssertEqual(excerpt.effectiveLevel, .b1)
        XCTAssertTrue(excerpt.levelIsEstimate)
    }
}
