import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class ProgressPersistenceTests: XCTestCase {
    func testSessionPositionRoundTripsOnDisk() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = PersistenceStore(directory: directory)
        var snapshot = AppSnapshot()
        let lesson = BundledLessonFactory.make()
        snapshot.lessons = [lesson]
        snapshot.sessions[lesson.id] = SessionState(
            lessonId: lesson.id,
            excerptIndex: 3,
            practiceStep: .tutor,
            tutorTurnIndex: 1,
            translationRevealed: true,
            activePracticeSeconds: 120,
            breakSeconds: 15,
            backgroundSeconds: 40
        )
        try store.save(snapshot)

        let loaded = try store.load()
        let session = loaded.sessions[lesson.id]
        XCTAssertEqual(session?.excerptIndex, 3)
        XCTAssertEqual(session?.practiceStep, .tutor)
        XCTAssertEqual(session?.tutorTurnIndex, 1)
        XCTAssertEqual(session?.activePracticeSeconds ?? -1, 120, accuracy: 0.01)
        XCTAssertEqual(session?.breakSeconds ?? -1, 15, accuracy: 0.01)
        XCTAssertEqual(session?.backgroundSeconds ?? -1, 40, accuracy: 0.01)
    }

    func testActivePracticeTrackedSeparatelyFromBreaksAndBackground() {
        var state = SessionState(lessonId: "x")
        let clock = SessionClock()
        state = clock.tick(state: state, seconds: 10, scene: .active, planKind: .practice)
        state = clock.tick(state: state, seconds: 5, scene: .active, planKind: .breakTime)
        state = clock.tick(state: state, seconds: 8, scene: .background, planKind: .practice)
        XCTAssertEqual(state.activePracticeSeconds, 10, accuracy: 0.01)
        XCTAssertEqual(state.breakSeconds, 5, accuracy: 0.01)
        XCTAssertEqual(state.backgroundSeconds, 8, accuracy: 0.01)
    }

    func testSavedVideoLinksPersistWithoutCloud() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = PersistenceStore(directory: directory)
        var library = AppLibrary(snapshot: AppSnapshot(), bundledLesson: BundledLessonFactory.make())
        library.save(link: SavedVideoLink(
            title: "Deutsch im Café",
            urlString: "https://www.youtube.com/watch?v=dQw4w9wgGcQ&t=1m30s",
            provider: .youtube,
            topic: "Café",
            startSeconds: 90
        ))
        try store.save(library.snapshot)
        let loaded = try store.load()
        XCTAssertEqual(loaded.links.first?.startSeconds, 90)
        XCTAssertTrue(loaded.lessons.contains(where: \.isBundled))
    }
}
