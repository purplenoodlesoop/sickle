import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

void main() {
  test(
    "a link leaving a pinned tab's site peeks; a Today tab's does not",
    () async {
      final scope = await browsing();
      await scope.open("pinned");
      await scope.fire(tabPinned, "pinned").settled;
      await scope.open("today");
      final state = scope.state;
      const away = "https://other.example/";
      expect(state.peeks("pinned", away, from: url), isTrue);
      expect(state.peeks("pinned", "${url}page", from: url), isFalse);
      expect(state.peeks("today", away, from: url), isFalse);
    },
  );

  test("a Space set to peek everywhere peeks from Today too", () async {
    final scope = await browsing();
    await scope.open("today");
    await scope.fire(peekSet, (id: home, scope: PeekScope.all)).settled;
    expect(
      scope.state.peeks("today", "https://other.example/", from: url),
      isTrue,
    );
    await scope.fire(peekSet, (id: home, scope: PeekScope.off)).settled;
    expect(
      scope.state.peeks("today", "https://other.example/", from: url),
      isFalse,
    );
  });
}
