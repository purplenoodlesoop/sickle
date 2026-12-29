@testable import Sickle
import XCTest

final class PrivateSpaceTests: XCTestCase {
    func testThePrivateThemeIsBlack() {
        XCTAssertEqual(
            SpaceTheme.background(of: Space.incognito().theme, dark: true).hex,
            "#000000"
        )
    }
}
