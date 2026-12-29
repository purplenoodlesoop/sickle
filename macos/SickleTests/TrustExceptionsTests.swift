import Foundation
@testable import Sickle
import XCTest

final class TrustExceptionsTests: XCTestCase {
    private func response(_ url: String, hsts: String?) -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: url)!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: hsts.map { ["Strict-Transport-Security": $0] } ?? [:]
        )!
    }

    func testABypassIsPerHostAndNeverForAStrictHost() {
        let now = Date()
        let trust = TrustExceptions.empty.bypassing("Dev.Example")
        XCTAssertTrue(trust.allows("dev.example"))
        XCTAssertFalse(trust.allows("other.example"))
        let strict = trust.noting(
            response("https://dev.example/", hsts: "max-age=31536000; includeSubDomains"), at: now
        )
        XCTAssertFalse(strict.allows("dev.example"))
        XCTAssertFalse(strict.canBypass("api.dev.example"))
        XCTAssertTrue(strict.canBypass("example"))
    }

    func testAnHstsHeaderIsOnlyHonouredOverHttpsAndExpiresOrClears() {
        let now = Date()
        let plain = TrustExceptions.empty.noting(
            response("http://a.example/", hsts: "max-age=100"), at: now
        )
        XCTAssertTrue(plain.strict.isEmpty)
        let secure = plain.noting(response("https://a.example/", hsts: "max-age=100"), at: now)
        XCTAssertTrue(secure.isStrict("a.example", at: now))
        XCTAssertFalse(secure.isStrict("a.example", at: now.addingTimeInterval(101)))
        XCTAssertFalse(secure.isStrict("sub.a.example", at: now))
        let cleared = secure.noting(response("https://a.example/", hsts: "max-age=0"), at: now)
        XCTAssertTrue(cleared.strict.isEmpty)
        XCTAssertNil(TrustExceptions.rule(from: "includeSubDomains", at: now))
    }

    func testOnlyCertificateFailuresOfferAWayPast() {
        let bad = NSError(domain: NSURLErrorDomain, code: NSURLErrorServerCertificateUntrusted)
        let handshake = NSError(domain: NSURLErrorDomain, code: NSURLErrorSecureConnectionFailed)
        XCTAssertTrue(TrustExceptions.isCertificateFailure(bad))
        XCTAssertFalse(TrustExceptions.isCertificateFailure(handshake))
        let url = URL(string: "https://self-signed.example/")!
        XCTAssertTrue(ErrorPage.html(for: bad, url: url).contains("Try again"))
        XCTAssertFalse(ErrorPage.html(for: bad, url: url).contains("Visit Anyway"))
        let page = ErrorPage.html(for: bad, url: url, bypass: URL(string: "sickle-trust://abc")!)
        XCTAssertTrue(page.contains("Visit Anyway"))
        XCTAssertTrue(page.contains("sickle-trust://abc"))
    }

    func testTheLinkLabelDropsSchemeAndTrailingSlash() {
        XCTAssertEqual(
            LinkLabel.text(for: URL(string: "https://www.example.com/a/")!),
            "example.com/a"
        )
        XCTAssertEqual(LinkLabel.text(for: URL(string: "mailto:a@b.c")!), "mailto:a@b.c")
    }
}
