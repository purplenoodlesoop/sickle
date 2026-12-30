import AppKit
@testable import Sickle
import WebKit
import XCTest

final class StandingTests: XCTestCase {
    /// WebKit takes a sound without a single wave for a sound, so this one is heard by nobody. It
    /// plays none in a page that is in no window.
    @MainActor
    func testSoundThatStandsInNoElementOfThePageIsNoticed() async throws {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let page = WKWebView(frame: .zero, configuration: configuration)
        let panel = NSPanel(
            contentRect: NSRect(x: -4000, y: -4000, width: 300, height: 200),
            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.contentView = page
        panel.orderFrontRegardless()
        defer { panel.close() }
        let loaded = expectation(description: "loaded")
        let loading = page.observe(\.isLoading, options: [.old, .new]) { _, change in
            if change.oldValue == true, change.newValue == false { loaded.fulfill() }
        }
        page.loadHTMLString("<p>Nothing plays here.</p>", baseURL: nil)
        await fulfillment(of: [loaded], timeout: 20)
        loading.invalidate()
        var heard: [Bool] = []
        let began = expectation(description: "began")
        let ended = expectation(description: "ended")
        var watch: SoundWatch?
        watch = SoundWatch(page) {
            let now = watch?.isAudible == true
            guard heard.last != now else { return }
            heard.append(now)
            if heard == [true] { began.fulfill() }
            if heard == [true, false] { ended.fulfill() }
        }
        let play = """
        const rate = 8000, length = rate * 60, bytes = new DataView(new ArrayBuffer(44 + length * 2));
        const text = (at, word) => [...word].forEach((c, i) => bytes.setUint8(at + i, c.charCodeAt()));
        text(0, 'RIFF'); bytes.setUint32(4, 36 + length * 2, true); text(8, 'WAVEfmt ');
        bytes.setUint32(16, 16, true); bytes.setUint16(20, 1, true); bytes.setUint16(22, 1, true);
        bytes.setUint32(24, rate, true); bytes.setUint32(28, rate * 2, true);
        bytes.setUint16(32, 2, true); bytes.setUint16(34, 16, true);
        text(36, 'data'); bytes.setUint32(40, length * 2, true);
        window.player = new Audio(URL.createObjectURL(new Blob([bytes], { type: 'audio/wav' })));
        window.player.play();
        document.querySelectorAll('audio').length;
        """
        let standing = try await page.evaluateJavaScript(play) as? Int
        XCTAssertEqual(standing, 0)
        await fulfillment(of: [began], timeout: 20)
        _ = try await page.evaluateJavaScript("window.player.pause()")
        await fulfillment(of: [ended], timeout: 20)
    }

    @MainActor
    func testWhatPlaysCountsAsUseAndSoDoesTheTimeAfterIt() async {
        let rested = expectation(description: "rested")
        let plays = PlayWatch(rest: .milliseconds(200)) { rested.fulfill() }
        XCTAssertFalse(plays.isInUse(playing: false))
        XCTAssertTrue(plays.isInUse(playing: true))
        XCTAssertTrue(plays.isInUse(playing: false))
        await fulfillment(of: [rested], timeout: 10)
        XCTAssertFalse(plays.isInUse(playing: false))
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
