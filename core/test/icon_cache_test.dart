import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

void main() {
  test("a page's own icons come first, the site's favicon.ico last", () {
    final found = IconCache.candidates([
      "https://a.example/favicon.svg",
      "https://a.example/icon.ico",
      "https://a.example/apple-touch-icon.png",
      "https://a.example/icon-32.png",
    ], "https://a.example/page?x=1");
    expect(found, [
      "https://a.example/apple-touch-icon.png",
      "https://a.example/icon-32.png",
      "https://a.example/icon.ico",
      "https://a.example/favicon.ico",
    ]);
  });
}
