@testable import Sickle
import XCTest

final class ChromeTests: XCTestCase {
    func testTheBackgroundIsQuantisedSoBothSidesAgree() {
        let rgb = SpaceTheme.background(of: .standard, dark: true)
        XCTAssertEqual(rgb.hex, "#2C293D")
        XCTAssertEqual(rgb.red, 44 / 255)
        XCTAssertEqual(SpaceTheme.background(of: nil, dark: true), rgb)
    }

    func testTheGradientEndDeepensTheBaseHue() {
        XCTAssertEqual(SpaceTheme.backgroundEnd(of: .standard, dark: true).hex, "#2C293D")
        var gradient = SpaceTheme.standard
        gradient.gradient = true
        XCTAssertEqual(SpaceTheme.backgroundEnd(of: gradient, dark: true).hex, "#201951")
        XCTAssertEqual(SpaceTheme.backgroundEnd(of: gradient, dark: false).hex, "#D7D1FA")
    }

    func testTheLightBackgroundStaysNearWhite() {
        XCTAssertEqual(SpaceTheme.background(of: .standard, dark: false).hex, "#E5E2F7")
    }

    func testThePreviewPointIsMeasuredInsideTheOverlay() {
        let point = OverlayController.previewPoint(
            sidebar: NSRect(x: 100, y: 100, width: 260, height: 800),
            panel: NSRect(x: 100, y: 100, width: 1280, height: 772),
            rowTop: 300
        )
        XCTAssertEqual(point.x, 266)
        XCTAssertEqual(point.y, 272)
    }

    func testSteppingWrapsThroughTheSelectionOrder() {
        let ids = ["a", "b", "c"].map(TabID.init(rawValue:))
        XCTAssertEqual(ids.stepped(from: ids[2], by: 1), ids[0])
        XCTAssertEqual(ids.stepped(from: ids[0], by: -1), ids[2])
        XCTAssertEqual(ids.stepped(from: nil, by: 1), ids[0])
        XCTAssertNil([TabID]().stepped(from: nil, by: 1))
    }
}
