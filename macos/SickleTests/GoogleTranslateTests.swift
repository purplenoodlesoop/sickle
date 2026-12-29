import Foundation
@testable import Sickle
import XCTest

final class GoogleTranslateTests: XCTestCase {
    func testAnswersComeBackInOrderInEitherShape() throws {
        let plain = try GoogleTranslate.parse(Data(#"["Hello","World"]"#.utf8))
        XCTAssertEqual(plain, ["Hello", "World"])
        let detected = try GoogleTranslate.parse(Data(#"[["Hello","he"],["World","he"]]"#.utf8))
        XCTAssertEqual(detected, ["Hello", "World"])
        XCTAssertThrowsError(try GoogleTranslate.parse(Data(#"{"error":1}"#.utf8)))
    }

    func testTheRequestCarriesEveryTextAndTheTargetLanguage() {
        let request = GoogleTranslate.request(["שלום", "a&b"], to: "en")
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertTrue(request.url!.query!.contains("tl=en"))
        XCTAssertTrue(request.url!.query!.contains("sl=auto"))
        let body = String(decoding: request.httpBody ?? Data(), as: UTF8.self)
        XCTAssertEqual(body, "q=%D7%A9%D7%9C%D7%95%D7%9D&q=a%26b")
    }

    func testTheTargetFollowsTheMacsLanguage() {
        XCTAssertEqual(GoogleTranslate.target(for: Locale(identifier: "en_IL")), "en")
        XCTAssertEqual(GoogleTranslate.target(for: Locale(identifier: "he_IL")), "he")
        XCTAssertEqual(GoogleTranslate.target(for: Locale(identifier: "zh_TW")), "zh-TW")
        XCTAssertEqual(GoogleTranslate.target(for: Locale(identifier: "zh_CN")), "zh-CN")
    }
}
