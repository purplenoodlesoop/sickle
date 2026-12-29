import Foundation
@testable import Sickle
import XCTest

final class ContentRulesTests: XCTestCase {
    func testDomainAnchoredRulesMatchTheHostAndItsSubdomains() {
        let rules = ContentRules.convert("||ads.example.com^")
        XCTAssertEqual(rules.count, 1)
        let filter = rules[0].trigger.urlFilter
        let regex = try! NSRegularExpression(pattern: filter)
        func matches(_ url: String) -> Bool {
            regex.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)) != nil
        }
        XCTAssertTrue(matches("https://ads.example.com/pixel.gif"))
        XCTAssertTrue(matches("http://cdn.ads.example.com/x"))
        XCTAssertFalse(matches("https://example.com/ads.example.com"))
        XCTAssertEqual(rules[0].action.type, "block")
    }

    func testOptionsBecomeResourceTypesLoadTypeAndDomains() {
        let rules = ContentRules
            .convert("/banner.$script,third-party,domain=news.example|~blog.example")
        XCTAssertEqual(rules.count, 0)
        let simple = ContentRules.convert("/banner.$script,third-party,domain=news.example")
        XCTAssertEqual(simple[0].trigger.resourceType, ["script"])
        XCTAssertEqual(simple[0].trigger.loadType, ["third-party"])
        XCTAssertEqual(simple[0].trigger.ifDomain, ["*news.example"])
    }

    func testCosmeticRulesHideSelectorsOnTheirDomains() {
        let rules = ContentRules
            .convert("example.com,~sub.example.com###ad\n##.promo\n##div:has(.x)")
        XCTAssertEqual(rules.count, 1)
        XCTAssertEqual(rules[0].action.type, "css-display-none")
        XCTAssertEqual(rules[0].action.selector, ".promo")
        let domainOnly = ContentRules.convert("example.com###ad")
        XCTAssertEqual(domainOnly[0].trigger.ifDomain, ["*example.com"])
        XCTAssertEqual(domainOnly[0].action.selector, "#ad")
    }

    func testCosmeticExceptionsKeepASitesOwnElements() {
        let rules = ContentRules.convert(
            "##.video-ads\nyoutube.com#@#.video-ads\nexample.com##.x\nexample.com#@#.x"
        )
        XCTAssertEqual(rules.count, 1)
        XCTAssertEqual(rules[0].action.selector, ".video-ads")
        XCTAssertNil(rules[0].trigger.ifDomain)
        XCTAssertEqual(rules[0].trigger.unlessDomain, ["*youtube.com"])
    }

    func testRegexRulesWithAlternationAreDroppedSinceWebKitRejectsThem() {
        let rules = ContentRules
            .convert("/^https?:\\/\\/.*\\.(club|xyz)\\/.*/\n/^https?:\\/\\/ads\\./")
        XCTAssertEqual(rules.map(\.trigger.urlFilter), ["^https?:\\/\\/ads\\."])
    }

    func testExceptionsComeLastAndUnsupportedOptionsAreDropped() {
        let text =
            "||a.com^\n@@||a.com/allowed^$script\n||b.com^$popup\n! comment\n[Adblock Plus 2.0]"
        let rules = ContentRules.convert(text)
        XCTAssertEqual(rules.map(\.action.type), ["block", "ignore-previous-rules"])
        XCTAssertEqual(rules[1].trigger.resourceType, ["script"])
    }

    func testGenericCosmeticRulesSurvive() {
        let rules = ContentRules.convert("###ad-banner-1\n##.adsbygoogle")
        XCTAssertEqual(rules.map(\.action.selector), ["#ad-banner-1", ".adsbygoogle"])
        XCTAssertEqual(rules.map(\.trigger.urlFilter), [".*", ".*"])
    }

    func testRegexRulesWebKitCannotCompileAreDropped() {
        XCTAssertTrue(ContentRules.convert("/^https?:\\/\\/104\\.154\\..{100,}/").isEmpty)
        XCTAssertEqual(ContentRules.convert("/^https?:\\/\\/ads[0-9]+\\.example\\.com/").count, 1)
    }

    func testJSONUsesWebKitKeysAndListsSplitAtTheLimit() {
        let json = ContentRules.json(ContentRules.convert("||a.com^$image"))
        XCTAssertTrue(json.contains("\"url-filter\""))
        XCTAssertTrue(json.contains("\"resource-type\":[\"image\"]"))
        let many = Array(
            repeating: ContentRule(trigger: .init(urlFilter: "x"), action: .init(type: "block")),
            count: 150_001
        )
        XCTAssertEqual(ContentRules.chunked(many).map(\.count), [150_000, 1])
    }

    func testListsMergeSoACustomExceptionOutranksEveryBlockAndCosmeticExemptionsCrossLists() {
        let converted = ContentRules.convert([
            "||ads.example^\n##.promo", "||tracker.example^",
            "@@||ads.example/ok^\nsub.example#@#.promo",
        ])
        XCTAssertEqual(converted.blocks.count, 2)
        XCTAssertEqual(converted.exceptions.count, 1)
        XCTAssertEqual(converted.cosmetic.first?.trigger.unlessDomain, ["*sub.example"])
        let chunks = ContentRules.networkChunks(converted)
        XCTAssertEqual(chunks.count, 1)
        XCTAssertEqual(chunks[0].map(\.action.type), ["block", "block", "ignore-previous-rules"])
        XCTAssertEqual(ContentRules.cosmeticChunks(converted).count, 1)
    }

    func testEveryNetworkChunkCarriesTheExceptions() {
        let block = ContentRule(trigger: .init(urlFilter: "x"), action: .init(type: "block"))
        let allow = ContentRule(
            trigger: .init(urlFilter: "y"), action: .init(type: "ignore-previous-rules")
        )
        let converted = ConvertedRules(
            blocks: Array(repeating: block, count: 150_001), cosmetic: [], exceptions: [allow]
        )
        let chunks = ContentRules.networkChunks(converted)
        XCTAssertEqual(chunks.count, 2)
        XCTAssertTrue(chunks.allSatisfy { $0.last == allow && $0.count <= 150_000 })
    }

    func testACosmeticExceptionOnASubdomainLiftsTheParentDomainRule() {
        let rules = ContentRules.convert("example.com##.x\nsub.example.com#@#.x")
        XCTAssertTrue(rules.isEmpty)
    }
}
