@testable import Sickle
import XCTest

final class MediaTests: XCTestCase {
    func testASilentFrameNeverHidesAPlayingOne() {
        let main = MediaState(playing: true, hasVideo: true, title: "Film", muted: false)
        let advert = MediaState(playing: false, hasVideo: false, title: "", muted: false)
        XCTAssertEqual(MediaState.merged(["main": main, "https://ads.example/": advert]), main)
    }

    func testAPlayingFrameCountsWhenTheMainFrameIsQuiet() {
        let main = MediaState(playing: false, hasVideo: false, title: "Article", muted: false)
        let embed = MediaState(playing: true, hasVideo: true, title: "Clip", muted: true)
        let merged = MediaState.merged(["main": main, "https://player.example/": embed])
        XCTAssertTrue(merged.playing)
        XCTAssertEqual(merged.title, "Clip")
        XCTAssertTrue(merged.muted)
    }

    func testNothingPlayingIsSilent() {
        XCTAssertEqual(MediaState.merged(["main": .silent]), .silent)
    }
}
