import "dart:convert";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

IList<ContentRule> convert(String text) => ContentRules.convert([text]).all;

const block = ContentRule(
  trigger: ContentTrigger(urlFilter: "x"),
  action: ContentAction(type: "block"),
);

void main() {
  test("domain anchored rules match the host and its subdomains", () {
    final rules = convert("||ads.example.com^");
    expect(rules, hasLength(1));
    final regex = RegExp(rules.single.trigger.urlFilter);
    expect(regex.hasMatch("https://ads.example.com/pixel.gif"), isTrue);
    expect(regex.hasMatch("http://cdn.ads.example.com/x"), isTrue);
    expect(regex.hasMatch("https://example.com/ads.example.com"), isFalse);
    expect(rules.single.action.type, "block");
  });

  test("options become resource types, load type and domains", () {
    expect(
      convert(r"/banner.$script,third-party,domain=news.example|~blog.example"),
      isEmpty,
    );
    final simple = convert(r"/banner.$script,third-party,domain=news.example");
    expect(simple.single.trigger.resourceType, ["script"]);
    expect(simple.single.trigger.loadType, ["third-party"]);
    expect(simple.single.trigger.ifDomain, ["*news.example"]);
  });

  test("cosmetic rules hide selectors on their domains", () {
    final rules = convert(
      "example.com,~sub.example.com###ad\n##.promo\n##div:has(.x)",
    );
    expect(rules, hasLength(1));
    expect(rules.single.action.type, "css-display-none");
    expect(rules.single.action.selector, ".promo");
    final domainOnly = convert("example.com###ad");
    expect(domainOnly.single.trigger.ifDomain, ["*example.com"]);
    expect(domainOnly.single.action.selector, "#ad");
  });

  test("cosmetic exceptions keep a site's own elements", () {
    final rules = convert(
      [
        "##.video-ads",
        "youtube.com#@#.video-ads",
        "example.com##.x",
        "example.com#@#.x",
      ].join("\n"),
    );
    expect(rules, hasLength(1));
    expect(rules.single.action.selector, ".video-ads");
    expect(rules.single.trigger.ifDomain, isNull);
    expect(rules.single.trigger.unlessDomain, ["*youtube.com"]);
  });

  test("regex rules with alternation are dropped as WebKit rejects them", () {
    final rules = convert(
      r"/^https?:\/\/.*\.(club|xyz)\/.*/"
      "\n"
      r"/^https?:\/\/ads\./",
    );
    expect(rules.map((r) => r.trigger.urlFilter), [r"^https?:\/\/ads\."]);
  });

  test("exceptions come last and unsupported options are dropped", () {
    final rules = convert(
      [
        "||a.com^",
        r"@@||a.com/allowed^$script",
        r"||b.com^$popup",
        "! comment",
        "[Adblock Plus 2.0]",
      ].join("\n"),
    );
    expect(rules.map((r) => r.action.type), ["block", "ignore-previous-rules"]);
    expect(rules[1].trigger.resourceType, ["script"]);
  });

  test("generic cosmetic rules survive", () {
    final rules = convert("###ad-banner-1\n##.adsbygoogle");
    expect(rules.map((r) => r.action.selector), [
      "#ad-banner-1",
      ".adsbygoogle",
    ]);
    expect(rules.map((r) => r.trigger.urlFilter), [".*", ".*"]);
  });

  test("regex rules WebKit cannot compile are dropped", () {
    expect(convert(r"/^https?:\/\/104\.154\..{100,}/"), isEmpty);
    expect(convert(r"/^https?:\/\/ads[0-9]+\.example\.com/"), hasLength(1));
  });

  test("the JSON uses WebKit's keys and lists split at the limit", () {
    final json = ContentRules.json(convert(r"||a.com^$image"));
    expect(json, contains('"url-filter"'));
    expect(json, contains('"resource-type":["image"]'));
    expect(jsonDecode(json), isA<List<Object?>>());
    final many = IList(List.filled(150001, block));
    expect(ContentRules.chunked(many).map((c) => c.length), [150000, 1]);
  });

  test("lists merge so a custom exception outranks every block", () {
    final converted = ContentRules.convert([
      "||ads.example^\n##.promo",
      "||tracker.example^",
      "@@||ads.example/ok^\nsub.example#@#.promo",
    ]);
    expect(converted.blocks, hasLength(2));
    expect(converted.exceptions, hasLength(1));
    expect(converted.cosmetic.first.trigger.unlessDomain, ["*sub.example"]);
    final chunks = ContentRules.networkChunks(converted);
    expect(chunks, hasLength(1));
    expect(chunks.single.map((r) => r.action.type), [
      "block",
      "block",
      "ignore-previous-rules",
    ]);
    expect(ContentRules.cosmeticChunks(converted), hasLength(1));
  });

  test("every network chunk carries the exceptions", () {
    const allow = ContentRule(
      trigger: ContentTrigger(urlFilter: "y"),
      action: ContentAction(type: "ignore-previous-rules"),
    );
    final converted = ConvertedRules(
      blocks: IList(List.filled(150001, block)),
      exceptions: IList(const [allow]),
    );
    final chunks = ContentRules.networkChunks(converted);
    expect(chunks, hasLength(2));
    expect(chunks.every((c) => c.last == allow && c.length <= 150000), isTrue);
  });

  test("an exception on a subdomain lifts the parent domain's rule", () {
    expect(convert("example.com##.x\nsub.example.com#@#.x"), isEmpty);
  });
}
