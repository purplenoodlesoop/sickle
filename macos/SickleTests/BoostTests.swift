import Foundation
@testable import Sickle
import XCTest

final class BoostTests: XCTestCase {
    private func files(_ boost: Boost, css: String = "", script: String = "") -> BoostFiles {
        BoostFiles(manifest: boost, css: css, script: script)
    }

    func testASiteBoostMatchesEveryPageOfItsHost() {
        let url = URL(string: "https://en.wikipedia.org/wiki/Rainbow")!
        let boost = Boost(name: "wiki", patterns: [Boost.patternForSite(url)])
        XCTAssertTrue(boost.matches(url))
        XCTAssertTrue(boost.matches(URL(string: "http://en.wikipedia.org/")!))
        XCTAssertFalse(boost.matches(URL(string: "https://de.wikipedia.org/")!))
    }

    func testAPatternNeverMatchesASiteThatMerelyQuotesIt() {
        let boost = Boost(name: "bank", patterns: ["*://bank.example/*"])
        XCTAssertTrue(boost.matches(URL(string: "https://bank.example/accounts?x=1")!))
        XCTAssertTrue(boost.matches(URL(string: "https://bank.example")!))
        XCTAssertFalse(boost.matches(URL(string: "https://evil.example/?x=://bank.example/")!))
        XCTAssertFalse(boost.matches(URL(string: "https://evil.example/#://bank.example/")!))
        XCTAssertFalse(boost.matches(URL(string: "https://bank.example.evil/")!))
        let wide = Boost(name: "wide", patterns: ["*://*.wikipedia.org/wiki/*"])
        XCTAssertTrue(wide.matches(URL(string: "https://en.wikipedia.org/wiki/Rainbow")!))
        XCTAssertTrue(wide.matches(URL(string: "https://wikipedia.org/wiki/Rainbow")!))
        XCTAssertFalse(
            wide
                .matches(URL(string: "https://evil.org/wiki/?u=https://en.wikipedia.org/wiki/")!)
        )
        XCTAssertFalse(wide.matches(URL(string: "https://en.wikipedia.org/w/index.php")!))
    }

    func testADisabledBoostMatchesNothing() {
        var boost = Boost(name: "x", patterns: ["*"])
        boost.enabled = false
        XCTAssertFalse(boost.matches(URL(string: "https://example.com/")!))
    }

    func testGeneratedCSSCombinesZapsFontSchemeAndOwnCSS() {
        var boost = Boost(name: "x", patterns: ["*"])
        boost.zaps = ["#ad", ".promo"]
        boost.font = "Iowan Old Style"
        boost.colorScheme = .dark
        let css = files(boost, css: "body { margin: 0 }").generatedCSS
        XCTAssertTrue(css.contains("#ad, .promo { display: none !important; }"))
        XCTAssertTrue(css.contains("font-family: \"Iowan Old Style\" !important"))
        XCTAssertTrue(css.contains("color-scheme: dark"))
        XCTAssertTrue(css.hasSuffix("body { margin: 0 }"))
    }

    @MainActor
    func testTheBundleCarriesEachScriptWithItsSensitivePageRule() {
        var open = Boost(name: "open", patterns: ["*"])
        open.allowScriptsOnSensitive = true
        let guarded = Boost(name: "guarded", patterns: ["*"])
        let both = [files(open, script: "a()"), files(guarded, css: "b {}", script: "b()")]
        let bundle = BoostScript.bundle(for: both)
        let scripts = bundle["scripts"] as? [[String: Any]] ?? []
        XCTAssertEqual(bundle["css"] as? String, "b {}")
        XCTAssertEqual(scripts.map { $0["source"] as? String }, ["a()", "b()"])
        XCTAssertEqual(scripts.map { $0["allowSensitive"] as? Bool }, [true, false])
        XCTAssertNotEqual(
            BoostScript.sources(for: both), BoostScript.sources(for: [files(
                guarded,
                script: "b()"
            )])
        )
    }

    func testTheManifestRoundTripsAndOldOnesDecodeWithDefaults() throws {
        var boost = Boost(name: "x", patterns: ["*://a.b/*"])
        boost.zaps = ["#x"]
        let data = try Profile.encoder.encode(boost)
        XCTAssertEqual(try Profile.decoder.decode(Boost.self, from: data), boost)
        let old = Data("{\"id\":\"old\",\"name\":\"Old\",\"patterns\":[\"*\"]}".utf8)
        let decoded = try Profile.decoder.decode(Boost.self, from: old)
        XCTAssertTrue(decoded.enabled)
        XCTAssertEqual(decoded.colorScheme, .auto)
    }
}
