import XCTest
#if canImport(GermanTranslatorCore)
@testable import GermanTranslatorCore
#else
@testable import GermanTranslator
#endif

final class AppVersionTests: XCTestCase {
    func testAlbanianLineUsesVersionAndBuildLabels() {
        XCTAssertEqual(
            AppVersion.albanianLine(version: "1.0", build: "2"),
            "Versioni 1.0 · Ndërtimi 2"
        )
    }

    func testMissingValuesUseEmDashPlaceholder() {
        XCTAssertEqual(
            AppVersion.albanianLine(version: "—", build: "—"),
            "Versioni — · Ndërtimi —"
        )
    }
}
