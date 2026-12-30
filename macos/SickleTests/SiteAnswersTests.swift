import Foundation
@testable import Sickle
import XCTest

final class SiteAnswersTests: XCTestCase {
    func testACameraAndMicrophoneAnswerCoversEachAloneUntilAnExactOneExists() {
        let both = SiteAnswers.none.answering(
            host: "meet.example",
            kind: .cameraAndMicrophone,
            granted: true
        )
        XCTAssertEqual(both.captureAnswer(host: "meet.example", kind: .camera), true)
        XCTAssertEqual(both.captureAnswer(host: "meet.example", kind: .microphone), true)
        XCTAssertNil(both.captureAnswer(host: "meet.example", kind: .location))
        XCTAssertNil(both.captureAnswer(host: "other.example", kind: .camera))
        let denied = both.answering(host: "meet.example", kind: .camera, granted: false)
        XCTAssertEqual(denied.captureAnswer(host: "meet.example", kind: .camera), false)
        XCTAssertEqual(denied.capture.count, 2)
    }

    func testForgettingAnAnswerMakesTheSiteAskAgainForThatKindOnly() {
        let answers = SiteAnswers.none
            .answering(host: "meet.example", kind: .microphone, granted: false)
            .answering(host: "meet.example", kind: .camera, granted: true)
        let forgotten = answers.forgetting(host: "meet.example", kind: .microphone)
        XCTAssertNil(forgotten.captureAnswer(host: "meet.example", kind: .microphone))
        XCTAssertEqual(forgotten.captureAnswer(host: "meet.example", kind: .camera), true)
    }

    func testAppLinksAndZoomAreRememberedPerSiteAndTheDefaultZoomIsForgotten() {
        let answers = SiteAnswers.none.allowingAppLink(host: "Zoom.us", scheme: "ZoomMtg")
        XCTAssertTrue(answers.allowsAppLink(host: "zoom.us", scheme: "zoommtg"))
        XCTAssertFalse(answers.allowsAppLink(host: "zoom.us", scheme: "slack"))
        let zoomed = answers.zooming("news.example", to: 1.3)
        XCTAssertEqual(zoomed.zoom(for: "news.example"), 1.3)
        XCTAssertEqual(zoomed.zoom(for: "other.example"), 1)
        XCTAssertTrue(zoomed.zooming("news.example", to: 1).zoom.isEmpty)
    }

    func testOldSettingsDecodeWithoutSiteAnswersAndKeepThemOnceAnswered() throws {
        let old = Data("{\"archiveRetentionDays\": 30}".utf8)
        let settings = try Profile.decoder.decode(Settings.self, from: old)
        XCTAssertEqual(settings.sites, .none)
        let answered = settings.withSites(
            settings.sites.answering(host: "a.example", kind: .location, granted: false)
        )
        XCTAssertEqual(answered.sites.captureAnswer(host: "a.example", kind: .location), false)
        let data = try Profile.encoder.encode(answered)
        XCTAssertEqual(try Profile.decoder.decode(Settings.self, from: data), answered)
    }

    func testASiteIsToldThatItMayNotifyAndThatItNoLongerMay() {
        let notify = { SiteAnswers.none.answering(
            host: "a.example",
            kind: .notifications,
            granted: $0
        ) }
        XCTAssertEqual(notify(true).notificationChanges(since: .none), ["a.example": true])
        XCTAssertEqual(notify(false).notificationChanges(since: notify(true)), ["a.example": false])
        XCTAssertEqual(
            SiteAnswers.none.notificationChanges(since: notify(true)),
            ["a.example": false]
        )
        XCTAssertEqual(notify(true).notificationChanges(since: notify(true)), [:])
    }
}
