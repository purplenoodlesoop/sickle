import Foundation
@testable import Sickle
import XCTest

final class PipScrubberTests: XCTestCase {
    func testTimesReadLikeAPlayer() {
        XCTAssertEqual(PipScrubber.text(0), "0:00")
        XCTAssertEqual(PipScrubber.text(65.9), "1:05")
        XCTAssertEqual(PipScrubber.text(3725), "1:02:05")
        XCTAssertEqual(PipScrubber.text(-3), "0:00")
    }

    @MainActor func testAVideoShownWhereItIsReportsItsRegionAndAFilledOneDoesNot() {
        let shown = TabHost.Playback([
            "t": 3.0,
            "d": 10.0,
            "x": 0.0,
            "y": 60.5,
            "rw": 990.0,
            "rh": 557.0,
        ])
        XCTAssertEqual(shown.region, NSRect(x: 0, y: 60.5, width: 990, height: 557))
        XCTAssertNil(TabHost.Playback(["t": 3.0, "w": 1920.0, "h": 1080.0]).region)
        XCTAssertNil(TabHost.Playback(["x": 0.0, "y": 0.0, "rw": 0.0, "rh": 10.0]).region)
    }
}
