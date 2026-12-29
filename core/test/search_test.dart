import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

SearchIndex index() => SearchIndex(
  tabs: IList(const [
    IndexedPage(
      id: "t1",
      title: "Rust book",
      url: "https://doc.rust-lang.org/book/",
      host: "doc.rust-lang.org",
    ),
    IndexedPage(id: "t2", title: "Mail", url: "https://mail.example.com/"),
  ]),
  spaces: IList(const [IndexedSpace(id: "s1", name: "Rust work")]),
  archive: IList(const [
    IndexedPage(id: "a1", title: "Rusty crates", url: "https://crates.io/"),
  ]),
  history: IList(const [
    IndexedVisit(url: "https://rust-lang.org/", title: "Rust"),
    IndexedVisit(url: "https://example.com/", title: ""),
  ]),
);

void main() {
  test("a typed address keeps its scheme, gains one, or is prose", () {
    expect("https://a.b/c".guessedUrl, "https://a.b/c");
    expect("localhost:3000".guessedUrl, "http://localhost:3000");
    expect("example.com/path".guessedUrl, "https://example.com/path");
    expect("rust book".guessedUrl, isNull);
    expect("nodots".guessedUrl, isNull);
    expect(".bad.com".guessedUrl, isNull);
  });

  test("an empty query lists recent history newest first", () {
    final recent = SearchEntries.of(index()).results("  ");
    expect(recent.map((r) => r.kind), everyElement(HitKind.history));
    expect(recent.first.title, "Rust");
    expect(recent.last.title, "https://example.com/");
  });

  test("results come grouped by kind", () {
    final found = SearchEntries.of(index()).results("rust");
    expect(found.map((r) => r.kind), [
      HitKind.search,
      HitKind.tab,
      HitKind.space,
      HitKind.archived,
      HitKind.history,
    ]);
    expect(found.map((r) => r.id), [
      "search:rust",
      "tab:t1",
      "space:s1",
      "archived:a1",
      "url:https://rust-lang.org/",
    ]);
    expect(found[1].subtitle, "doc.rust-lang.org");
  });

  test("a typed address leads with a url result", () {
    final found = SearchEntries.of(index()).results("mail.example.com");
    expect(found.first.id, "url:https://mail.example.com");
    expect(found.first.kind, HitKind.url);
    expect(found[1].kind, HitKind.search);
    expect(found[2].id, "tab:t2");
  });

  test("a title that starts with the query outranks a substring", () {
    final entries = SearchEntries.of(
      SearchIndex(
        tabs: IList(const [
          IndexedPage(id: "old", title: "GitHub", url: "https://github.com/"),
          IndexedPage(id: "hub", title: "Hub of Gits", url: "https://x.y/"),
          IndexedPage(
            id: "new",
            title: "Git book",
            url: "https://git-scm.com/",
          ),
        ]),
      ),
    );
    final tabs = entries.results("git").where((r) => r.kind == HitKind.tab);
    expect(tabs.map((r) => r.id), ["tab:old", "tab:new", "tab:hub"]);
  });

  test("actions match on their titles", () {
    final found = SearchEntries.of(index()).results("zoom");
    final actions = found.where((r) => r.kind == HitKind.action);
    expect(actions.map((r) => r.id), ["action:zoomIn", "action:zoomOut"]);
    expect(const CommandCatalog().title("zoomReset"), "Actual size");
    expect(const CommandCatalog().title("unknown"), "unknown");
  });

  test("the index lists Favorites, then this Space, then the others", () async {
    final scope = await browsing();
    await scope
        .fire(spaceCreated, const Space(id: "work", name: "Work"))
        .settled;
    await scope.open("w", space: "work");
    await scope.open("h");
    await scope.fire(tabFavorited, "h").settled;
    await scope.open("own");
    final built = scope.state.searchIndex(home);
    expect(built.tabs.map((t) => t.id), ["h", "own", "w"]);
    expect(built.spaces.map((s) => s.name), ["Personal", "Work"]);
  });

  test("a private Space's index holds only its own tabs", () async {
    final scope = await browsing();
    await scope.open("public");
    await scope.fire(spaceCreated, Space.incognito("private")).settled;
    await scope.open("secret", space: "private");
    await scope.fire(pageVisited, (url: url, title: "Seen", at: now)).settled;
    final built = scope.state.searchIndex("private");
    expect(built.isPrivate, isTrue);
    expect(built.tabs.map((t) => t.id), ["secret"]);
    expect(built.history, isEmpty);
    expect(built.spaces, isEmpty);
  });

  test("a phone offers only the actions a phone carries out", () {
    final entries = SearchEntries.of(index());
    final phone = entries
        .results("private", catalog: const CommandCatalog(phone: true))
        .where((r) => r.kind == HitKind.action);
    expect(phone.map((r) => r.id), ["action:newPrivateSpace"]);
    final zoom = entries
        .results("zoom", catalog: const CommandCatalog(phone: true))
        .where((r) => r.kind == HitKind.action);
    expect(zoom, isEmpty);
    final favorite = entries
        .results("favorites", catalog: const CommandCatalog(phone: true))
        .where((r) => r.kind == HitKind.action);
    expect(favorite.map((r) => r.id), ["action:favoriteTab"]);
  });
}
