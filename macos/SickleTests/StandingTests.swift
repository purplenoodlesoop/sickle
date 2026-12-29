import AppKit
@testable import Sickle
import XCTest

final class StandingTests: XCTestCase {
    @MainActor
    func testTheScreenIsWatchedUnlessItSleepsOrIsAnothersAndSaysWhenThatChanges() {
        let screen = Screen(asleep: false, ours: true)
        var changes = 0
        screen.changed = { changes += 1 }
        let center = NSWorkspace.shared.notificationCenter
        XCTAssertTrue(screen.watched)
        center.post(name: NSWorkspace.screensDidSleepNotification, object: nil)
        XCTAssertFalse(screen.watched)
        center.post(name: NSWorkspace.sessionDidResignActiveNotification, object: nil)
        center.post(name: NSWorkspace.screensDidWakeNotification, object: nil)
        XCTAssertFalse(screen.watched)
        center.post(name: NSWorkspace.sessionDidBecomeActiveNotification, object: nil)
        XCTAssertTrue(screen.watched)
        XCTAssertEqual(changes, 4)
    }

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
