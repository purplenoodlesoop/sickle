import AppKit
@testable import Sickle
import XCTest

@MainActor
final class ExternalLinksTests: XCTestCase {
    /// `open -g`, or a click with Command held, leaves out what macOS adds to every other link.
    func testALinkBringsSickleForwardUnlessItWasOpenedToStayBehind() {
        let link = NSAppleEventDescriptor(
            eventClass: AEEventClass(kInternetEventClass), eventID: AEEventID(kAEGetURL),
            targetDescriptor: nil, returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        XCTAssertFalse(ExternalLinks.isExpectedInFront(link))
        link.setParam(
            NSAppleEventDescriptor(boolean: true),
            forKeyword: AEKeyword(kAEApplicationActivationExpected)
        )
        XCTAssertTrue(ExternalLinks.isExpectedInFront(link))
    }
}
