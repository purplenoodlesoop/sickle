@testable import Sickle
import XCTest

@MainActor
final class SleepWatchTests: XCTestCase {
    private let video = TabID(rawValue: "video")

    func testAPausedTabThatStartsByItselfAfterWakingIsPausedUntilTheUserActs() {
        let watch = SleepWatch()
        let start = Date()
        _ = watch.noted(video, playing: false, at: start)
        watch.away()
        watch.back(at: start.addingTimeInterval(600))
        XCTAssertTrue(watch.noted(video, playing: true, at: start.addingTimeInterval(607)))
        XCTAssertFalse(watch.noted(video, playing: false, at: start.addingTimeInterval(607)))
        watch.touched()
        XCTAssertFalse(watch.noted(video, playing: true, at: start.addingTimeInterval(608)))
    }

    func testATabWebKitResumesAsStillPlayingIsPausedToo() {
        let watch = SleepWatch()
        let start = Date()
        _ = watch.noted(video, playing: true, at: start)
        watch.away()
        watch.back(at: start.addingTimeInterval(60))
        XCTAssertTrue(watch.noted(video, playing: true, at: start.addingTimeInterval(61)))
    }

    func testABackgroundTabStartingHalfAMinuteAfterWakingIsStillPaused() {
        let watch = SleepWatch()
        let start = Date()
        watch.away()
        watch.back(at: start)
        XCTAssertTrue(watch.noted(video, playing: true, at: start.addingTimeInterval(28)))
        XCTAssertTrue(watch.noted(video, playing: true, at: start.addingTimeInterval(120)))
    }

    func testTheHoldEndsSomeTimeAfterWaking() {
        let watch = SleepWatch()
        let start = Date()
        watch.away()
        watch.back(at: start)
        XCTAssertFalse(watch.noted(
            video, playing: true, at: start.addingTimeInterval(1 + SleepWatch.settle)
        ))
    }

    func testWakingWithoutHavingSleptHoldsNothing() {
        let watch = SleepWatch()
        let start = Date()
        watch.back(at: start)
        XCTAssertFalse(watch.noted(video, playing: true, at: start.addingTimeInterval(2)))
    }
}
