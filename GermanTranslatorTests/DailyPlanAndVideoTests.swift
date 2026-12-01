import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class DailyPlanAndVideoTests: XCTestCase {
    func testDefaultPlanHasFourPracticeBlocksThreeBreaksAndReview() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let plan = DailyPlanEngine().makePlan(for: date, calendar: calendar)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .practice }.count, 4)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .breakTime }.count, 3)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .review }.count, 1)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .practice }.first?.duration, 12 * 60)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .breakTime }.first?.duration, 2 * 60)
        XCTAssertEqual(plan.blocks.filter { $0.kind == .review }.first?.duration, 6 * 60)
        XCTAssertEqual(plan.blocks.first?.listeningShare ?? 0, 0.6, accuracy: 0.001)
        XCTAssertEqual(plan.blocks.first?.activeShare ?? 0, 0.4, accuracy: 0.001)
        XCTAssertEqual(plan.dateKey, "2026-12-01")
    }

    func testPlanAdvancesFromPracticeToBreak() {
        var plan = DailyPlanEngine().makePlan()
        plan = DailyPlanEngine().advance(plan: plan, seconds: 12 * 60, kind: .practice)
        XCTAssertEqual(plan.currentBlock?.kind, .breakTime)
    }

    func testYouTubeTimestampParsing() {
        let parsed = VideoURLParser().parse("https://www.youtube.com/watch?v=abcdefghijk&t=1m30s")
        XCTAssertEqual(parsed?.provider, .youtube)
        XCTAssertEqual(parsed?.videoID, "abcdefghijk")
        XCTAssertEqual(parsed?.startSeconds ?? -1, 90, accuracy: 0.1)
        XCTAssertTrue(parsed?.embedURL?.contains("start=90") ?? false)
    }

    func testVimeoAndGenericLinks() {
        let vimeo = VideoURLParser().parse("https://vimeo.com/123456789#t=15s")
        XCTAssertEqual(vimeo?.provider, .vimeo)
        XCTAssertEqual(vimeo?.startSeconds ?? -1, 15, accuracy: 0.1)
        let other = VideoURLParser().parse("https://example.com/lesson.mp4?start=12")
        XCTAssertEqual(other?.provider, .other)
        XCTAssertEqual(other?.startSeconds ?? -1, 12, accuracy: 0.1)
    }

    func testDiscoveryURLsContainTopic() {
        let query = VideoDiscoveryQuery(topic: "Bäckerei")
        XCTAssertTrue(query.youtubeURL.contains("youtube.com"))
        XCTAssertTrue(query.googleVideosURL.contains("tbm=vid"))
        XCTAssertTrue(query.youtubeURL.lowercased().contains("deutsch"))
    }

    func testLexiconTranslatesBundledGreetingOffline() {
        let translated = OnDevicePhraseTranslator().translateGermanToAlbanian("Guten Morgen")
        XCTAssertTrue(translated.text.lowercased().contains("mirëmëngjes") || translated.text.lowercased().contains("miremengjes"))
        XCTAssertEqual(translated.engine, "lexicon-on-device")
    }
}
