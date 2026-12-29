import Foundation
@testable import Sickle
import XCTest

final class RulesTests: XCTestCase {
    private let work = SpaceID(rawValue: "work")

    private func rule(domain: String? = nil, pattern: String? = nil, app: String? = nil) -> Rule {
        Rule(
            match: RuleMatch(domain: domain, pattern: pattern, sourceApp: app),
            target: RuleTarget(space: work, folder: nil, tier: .today, littleWindow: false)
        )
    }

    func testDomainMatchesItselfAndSubdomains() {
        let rules = [rule(domain: "github.com")]
        XCTAssertNotNil(rules.route(URL(string: "https://github.com/x")!, sourceApp: nil))
        XCTAssertNotNil(rules.route(URL(string: "https://gist.github.com/")!, sourceApp: nil))
        XCTAssertNil(rules.route(URL(string: "https://notgithub.com/")!, sourceApp: nil))
    }

    func testPatternUsesStarAsWildcard() {
        let rules = [rule(pattern: "https://*.atlassian.net/browse/*")]
        XCTAssertNotNil(rules.route(
            URL(string: "https://acme.atlassian.net/browse/ABC-1")!,
            sourceApp: nil
        ))
        XCTAssertNil(rules.route(URL(string: "https://acme.atlassian.net/wiki")!, sourceApp: nil))
    }

    func testSourceAppMustMatchWhenGiven() {
        let rules = [rule(domain: "example.com", app: "com.apple.mail")]
        XCTAssertNotNil(rules.route(
            URL(string: "https://example.com/")!,
            sourceApp: "com.apple.mail"
        ))
        XCTAssertNil(rules.route(
            URL(string: "https://example.com/")!,
            sourceApp: "com.apple.Safari"
        ))
        XCTAssertNil(rules.route(URL(string: "https://example.com/")!, sourceApp: nil))
    }

    func testAnEmptyMatchNeverRoutes() {
        XCTAssertNil([rule()].route(URL(string: "https://example.com/")!, sourceApp: nil))
    }

    func testFirstRuleWinsAndMovingReorders() {
        let first = rule(domain: "example.com")
        let second = rule(domain: "example.com")
        let rules = [first, second]
        XCTAssertEqual(
            rules.route(URL(string: "https://example.com/")!, sourceApp: nil)?.id,
            first.id
        )
        let moved = rules.moving(second.id, to: 0)
        XCTAssertEqual(
            moved.route(URL(string: "https://example.com/")!, sourceApp: nil)?.id,
            second.id
        )
    }

    func testRouterFallsBackToTheCurrentSpace() {
        var state = State.initial()
        state.rules = [rule(domain: "github.com")]
        let personal = state.spaces[0].id
        let routed = Router(state: state).route(
            URL(string: "https://example.org/")!, sourceApp: nil, from: personal, allowLittle: true
        )
        XCTAssertEqual(routed?.space, personal)
        XCTAssertEqual(routed?.byRule, false)
    }
}
