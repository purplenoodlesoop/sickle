import AppKit
import Foundation
@testable import Sickle
import XCTest

final class PageHelperTests: XCTestCase {
    func testSiteDataCoversTheDomainAndItsSubdomains() {
        XCTAssertTrue(WebsiteData.covers("youtube.com", host: "www.youtube.com"))
        XCTAssertTrue(WebsiteData.covers("youtube.com", host: "youtube.com"))
        XCTAssertFalse(WebsiteData.covers("tube.com", host: "youtube.com"))
        XCTAssertFalse(WebsiteData.covers("google.com", host: "youtube.com"))
    }

    func testACrashingPageIsReloadedTwiceAMinuteAtMost() {
        XCTAssertFalse(CrashGuard.givesUp(after: 1))
        XCTAssertFalse(CrashGuard.givesUp(after: 2))
        XCTAssertTrue(CrashGuard.givesUp(after: 3))
    }

    func testAGrantedFolderCoversItsFilesOnly() {
        let folder = URL(fileURLWithPath: "/Users/someone/site")
        XCTAssertTrue(LocalFiles.covers(folder, folder.appending(path: "index.html")))
        XCTAssertTrue(LocalFiles.covers(folder, folder.appending(path: "css/a.css")))
        XCTAssertFalse(
            LocalFiles.covers(folder, URL(fileURLWithPath: "/Users/someone/site2/x.html"))
        )
    }

    func testANavigationLoopIsStopped() {
        var guarding = NavigationGuard()
        let start = Date(timeIntervalSince1970: 0)
        for step in 0 ..< 10 {
            XCTAssertFalse(guarding.overflows(at: start.addingTimeInterval(Double(step) * 0.5)))
        }
        XCTAssertTrue(guarding.overflows(at: start.addingTimeInterval(5)))
        XCTAssertFalse(guarding.overflows(at: start.addingTimeInterval(30)))
    }

    func testThePanelShowsTheVideosRectangleOfThePage() {
        let wide = PipScaler.videoRect(
            in: NSSize(width: 1000, height: 800), aspect: CGSize(width: 16, height: 9)
        )
        XCTAssertEqual(wide, NSRect(x: 0, y: 118.75, width: 1000, height: 562.5))
        let tall = PipScaler.videoRect(
            in: NSSize(width: 1600, height: 600), aspect: CGSize(width: 4, height: 3)
        )
        XCTAssertEqual(tall, NSRect(x: 400, y: 0, width: 800, height: 600))
    }

    func testASitePatternCoversItsSubdomains() {
        XCTAssertEqual(ExtensionStore.sitePattern(for: "www.netflix.com"), "*://*.netflix.com/*")
        XCTAssertEqual(ExtensionStore.sitePattern(for: "Example.org"), "*://*.example.org/*")
    }
}
