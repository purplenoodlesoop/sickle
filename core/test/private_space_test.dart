import "package:caffeine/caffeine.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

Future<Scope> withIncognito() async {
  final scope = await browsing();
  await scope.fire(spaceCreated, Space.incognito("private")).settled;
  await scope.open("secret", space: "private");
  return scope;
}

void main() {
  test("closing a private tab removes it without archiving", () async {
    final scope = await withIncognito();
    await scope.close("secret");
    expect(scope.state.tab("secret"), isNull);
    expect(scope.state.archive, isEmpty);
    expect(scope.state.space("private")?.selected, isNull);
  });

  test("archiving a private tab removes it", () async {
    final scope = await withIncognito();
    await scope.fire(tabArchived, (id: "secret", at: now)).settled;
    expect(scope.state.tab("secret"), isNull);
    expect(scope.state.archive, isEmpty);
  });

  test("a private tab cannot become a Favorite", () async {
    final scope = await withIncognito();
    final before = scope.state;
    await scope.fire(tabFavorited, "secret").settled;
    expect(scope.state, before);
  });

  test("the saved state has no private Space or session", () async {
    final scope = await withIncognito();
    await scope.fire(spaceShown, "private").settled;
    expect(scope.state.session.openSpaces, contains("private"));
    final saved = scope.state.persisted;
    expect(saved.spaces.any((s) => s.isPrivate), isFalse);
    expect(saved.session.openSpaces, isNot(contains("private")));
    expect(saved.session.activeSpace, isNot("private"));
    expect(scope.state.liveSpaces.every((s) => !s.isPrivate), isTrue);
  });

  test("removing the Space drops it and its archive", () async {
    final scope = await withIncognito();
    await scope.fire(spaceRemoved, "private").settled;
    expect(scope.state.space("private"), isNull);
    expect(scope.state.session.openSpaces, isNot(contains("private")));
  });

  test("the private theme cannot change", () async {
    final scope = await withIncognito();
    await scope.fire(themeSet, (
      id: "private",
      theme: SpaceTheme.standard,
    )).settled;
    expect(scope.state.space("private")?.theme, SpaceTheme.incognito);
  });
}
