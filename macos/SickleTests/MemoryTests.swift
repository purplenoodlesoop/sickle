@testable import Sickle
import WebKit
import XCTest

@MainActor
final class MemoryTests: XCTestCase {
    /// Through WebKit's own word, which is no public part of it: without it a page would grow
    /// unseen.
    func testAPageThatGrowsIsHeardOfAndWeighed() async throws {
        let watch = MemoryWatch()
        let grown = expectation(description: "grown")
        grown.assertForOverFulfill = false
        watch.changed = { grown.fulfill() }
        let configuration = WKWebViewConfiguration()
        configuration.processPool = PageProcesses.pool(steps: [100 << 20], every: 0.5)
        configuration.websiteDataStore = .nonPersistent()
        PageProcesses.report(configuration.websiteDataStore, to: watch)
        let page = WKWebView(frame: .zero, configuration: configuration)
        let small = WKWebView(frame: .zero, configuration: configuration)
        small.loadHTMLString("<p>small</p>", baseURL: nil)
        page.loadHTMLString("""
        <script>
        window.kept = new Uint8Array(300 << 20);
        for (let i = 0; i < kept.length; i += 4096) kept[i] = 1;
        </script>
        """, baseURL: nil)
        await fulfillment(of: [grown], timeout: 30)
        XCTAssertTrue(watch.hasGrown)
        let large = TabID(rawValue: "large"), other = TabID(rawValue: "small")
        let sizes = PageProcesses.footprints(of: [large: page, other: small])
        XCTAssertGreaterThan(try XCTUnwrap(sizes[large]), 300 << 20)
        XCTAssertLessThan(try XCTUnwrap(sizes[other]), 200 << 20)
    }

    func testTheWarningOfMacOSIsHeardAndSoIsItsEnd() {
        let watch = MemoryWatch()
        var heard: [Strain.Shortage] = []
        watch.changed = { heard.append(watch.shortage) }
        watch.heard(.warning)
        watch.heard(.critical)
        watch.heard(.normal)
        XCTAssertEqual(heard, [.warned, .critical, .none])
        XCTAssertEqual(watch.strain(of: [:], at: Date()).shortage, .none)
    }
}
