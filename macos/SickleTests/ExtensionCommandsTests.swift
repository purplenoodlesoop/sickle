import Foundation
@testable import Sickle
import XCTest

final class ExtensionCommandsTests: XCTestCase {
    func testCommandActionsRoundTripThroughTheirIdentifier() {
        let action = ExtensionStore.action("abcdefghijklmnopabcdefghijklmnop", "skip:next")
        XCTAssertEqual(action, "extension:abcdefghijklmnopabcdefghijklmnop:skip:next")
        let parts = ExtensionStore.parts(of: action)
        XCTAssertEqual(parts?.0, "abcdefghijklmnopabcdefghijklmnop")
        XCTAssertEqual(parts?.1, "skip:next")
        XCTAssertNil(ExtensionStore.parts(of: "newTab"))
    }

    func testAWindowFrameKeepsWhatTheExtensionLeftUnspecified() {
        let current = CGRect(x: 100, y: 200, width: 960, height: 680)
        let unspecified = CGFloat(Int32.min)
        let sized = ExtensionHost.frame(
            current, asking: CGRect(x: unspecified, y: unspecified, width: 520, height: 400)
        )
        XCTAssertEqual(sized, CGRect(x: 100, y: 200, width: 520, height: 400))
        let placed = ExtensionHost.frame(
            current, asking: CGRect(x: 10, y: 20, width: unspecified, height: 0)
        )
        XCTAssertEqual(placed, CGRect(x: 10, y: 20, width: 960, height: 680))
    }
}
