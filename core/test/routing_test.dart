import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

Rule rule(String id, {String? domain, String? pattern, String? app}) => Rule(
  id: id,
  match: RuleMatch(domain: domain, pattern: pattern, sourceApp: app),
  target: const RuleTarget(
    space: "work",
    tier: Tier.today,
    littleWindow: false,
  ),
);

void main() {
  test("a domain matches itself and its subdomains", () {
    final rules = IList([rule("r", domain: "github.com")]);
    expect(rules.route("https://github.com/x"), isNotNull);
    expect(rules.route("https://gist.github.com/"), isNotNull);
    expect(rules.route("https://notgithub.com/"), isNull);
  });

  test("a pattern uses a star as a wildcard", () {
    final rules = IList([
      rule("r", pattern: "https://*.atlassian.net/browse/*"),
    ]);
    expect(rules.route("https://acme.atlassian.net/browse/ABC-1"), isNotNull);
    expect(rules.route("https://acme.atlassian.net/wiki"), isNull);
  });

  test("the source app must match when given", () {
    final rules = IList([
      rule("r", domain: "example.com", app: "com.apple.mail"),
    ]);
    expect(
      rules.route("https://example.com/", sourceApp: "com.apple.mail"),
      isNotNull,
    );
    expect(
      rules.route("https://example.com/", sourceApp: "com.apple.Safari"),
      isNull,
    );
    expect(rules.route("https://example.com/"), isNull);
  });

  test("an empty match never routes", () {
    expect(IList([rule("r")]).route("https://example.com/"), isNull);
  });

  test("the first rule wins and moving reorders", () {
    final rules = IList([
      rule("first", domain: "example.com"),
      rule("second", domain: "example.com"),
    ]);
    expect(rules.route("https://example.com/")?.id, "first");
    expect(
      rules.moving("second", to: 0).route("https://example.com/")?.id,
      "second",
    );
  });

  test("the router falls back to the current Space", () {
    final state = State.initial(
      "personal",
    ).withRules(IList([rule("r", domain: "github.com")]));
    final routed = state.route(
      "https://example.org/",
      sourceApp: null,
      from: "personal",
      allowLittle: true,
    );
    expect(routed?.space, "personal");
    expect(routed?.byRule, isFalse);
  });
}
