import AppKit
@testable import Sickle
import XCTest

final class StandingTests: XCTestCase {
    /// If the sandbox kept this from Sickle, it would never know that nobody is there.
    func testTheSystemTellsTheSandboxOfTheLastTouch() throws {
        let anything = try XCTUnwrap(CGEventType(rawValue: ~0))
        let idle = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState, eventType: anything
        )
        XCTAssertGreaterThan(idle, 0)
        XCTAssertLessThan(idle, ProcessInfo.processInfo.systemUptime + 60)
    }

    func testAPageKeepsItsPlaceBesideItsHistory() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionStore(profile: Profile(directory: folder))
        let url = try XCTUnwrap(URL(string: "https://example.com/"))
        let tab = TabID(rawValue: "tab")
        store.save(tab, url: url, state: Data([1]), scroll: 700)
        store.settle()
        let kept = SessionStore(profile: Profile(directory: folder)).load(tab)
        XCTAssertEqual(kept?.url, url)
        XCTAssertEqual(kept?.state, Data([1]))
        XCTAssertEqual(kept?.scroll, 700)
    }
}
