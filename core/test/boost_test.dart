import "dart:convert";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

Boost boost(String name, Iterable<String> patterns) =>
    Boost(id: name, name: name, patterns: patterns.toIList());

void main() {
  test("a site Boost matches every page of its host", () {
    const url = "https://en.wikipedia.org/wiki/Rainbow";
    final site = boost("wiki", [Boost.patternForSite(url)]);
    expect(site.matches(url), isTrue);
    expect(site.matches("http://en.wikipedia.org/"), isTrue);
    expect(site.matches("https://de.wikipedia.org/"), isFalse);
  });

  test("a pattern never matches a site that merely quotes it", () {
    final bank = boost("bank", ["*://bank.example/*"]);
    expect(bank.matches("https://bank.example/accounts?x=1"), isTrue);
    expect(bank.matches("https://bank.example"), isTrue);
    expect(bank.matches("https://evil.example/?x=://bank.example/"), isFalse);
    expect(bank.matches("https://evil.example/#://bank.example/"), isFalse);
    expect(bank.matches("https://bank.example.evil/"), isFalse);
    final wide = boost("wide", ["*://*.wikipedia.org/wiki/*"]);
    expect(wide.matches("https://en.wikipedia.org/wiki/Rainbow"), isTrue);
    expect(wide.matches("https://wikipedia.org/wiki/Rainbow"), isTrue);
    expect(
      wide.matches("https://evil.org/wiki/?u=https://en.wikipedia.org/wiki/"),
      isFalse,
    );
    expect(wide.matches("https://en.wikipedia.org/w/index.php"), isFalse);
  });

  test("a disabled Boost matches nothing", () {
    expect(
      boost("x", [
        "*",
      ]).copyWith(enabled: false).matches("https://example.com/"),
      isFalse,
    );
  });

  test("the generated CSS combines zaps, font, scheme and own CSS", () {
    final css = BoostFiles(
      manifest: boost("x", ["*"]).copyWith(
        zaps: IList(const ["#ad", ".promo"]),
        font: "Iowan Old Style",
        colorScheme: BoostScheme.dark,
      ),
      css: "body { margin: 0 }",
    ).generatedCSS;
    expect(css, contains("#ad, .promo { display: none !important; }"));
    expect(css, contains('font-family: "Iowan Old Style" !important'));
    expect(css, contains("color-scheme: dark"));
    expect(css, endsWith("body { margin: 0 }"));
  });

  test("an old manifest reads with defaults", () {
    final old = Boost.fromJson(
      jsonDecode('{"id":"old","name":"Old","patterns":["*"]}')
          as Map<String, Object?>,
    );
    expect(old.enabled, isTrue);
    expect(old.colorScheme, BoostScheme.auto);
  });

  group("the Boosts folder", () {
    late Directory folder;

    setUp(() async => folder = await Directory.systemTemp.createTemp("boosts"));
    tearDown(() => folder.delete(recursive: true));

    Future<Scope> opened() async {
      final scope = Scope()..read(boosts);
      await scope.fire(profileOpened, Profile(folder)).settled;
      return scope;
    }

    test("a zap creates the site's Boost and survives reopening", () async {
      final scope = await opened();
      await scope.fire(zapAdded, (
        url: "https://news.example/story",
        selector: ".banner",
      )).settled;
      final found = scope.read(boosts).all.forSite("https://news.example/");
      expect(found?.manifest.zaps, [".banner"]);
      final again = await opened();
      expect(
        again.read(boosts).all.forSite("https://news.example/x")?.manifest.zaps,
        [".banner"],
      );
    });

    test("an exported Boost imports as a new one", () async {
      final scope = await opened();
      await scope.fire(siteBoostWanted, "https://a.example/").settled;
      final made = scope.read(boosts).all.single;
      await scope.fire(boostImported, BoostFolder.exported(made)).settled;
      final all = scope.read(boosts).all;
      expect(all, hasLength(2));
      expect(all.map((b) => b.manifest.patterns.single).toSet(), {
        "*://a.example/*",
      });
      expect(all.map((b) => b.manifest.id).toSet(), hasLength(2));
    });

    test("deleting removes the Boost and its folder", () async {
      final scope = await opened();
      await scope.fire(siteBoostWanted, "https://a.example/").settled;
      final id = scope.read(boosts).all.single.manifest.id;
      await scope.fire(boostDeleted, id).settled;
      expect(scope.read(boosts).all, isEmpty);
      expect(Directory("${folder.path}/boosts/$id").existsSync(), isFalse);
    });
  });
}
