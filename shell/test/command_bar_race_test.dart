import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/command_bar/store/suggester.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:sickle_core/sickle_core.dart" as core;

import "support/core_fixture.dart";

class _Host extends SidebarHost {
  @override
  Future<void> run(String resultId, String query) async {}

  @override
  Future<void> overlayDone(int generation) async {}
}

class _SlowSuggester implements Suggester {
  final ready = Completer<IList<String>>();

  @override
  Future<IList<String>> suggest(String query) => ready.future;
}

void main() {
  suggestionTests();
  test("suggestions arriving after Enter do not reopen the bar", () async {
    final api = _Host();
    final slow = _SlowSuggester();
    final scope = Scope(
      overrides: {
        host.overrideWith(Store<SidebarHost>.accum((_) => api)),
        suggester.overrideWith(Store<Suggester>.accum((_) => slow)),
        corePort.overrideWith(
          Store<CorePort>.accum((_) => FixedCore(Fixture.home())),
        ),
      },
    )..read(commandBar);
    await scope.fire(windowShown, "home").settled;
    scope.fire(commandBarOpened, (query: null, standalone: false));
    await Future<void>.delayed(Duration.zero);
    scope.fire(queryTyped, "rst");
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(commandBar).open, isTrue);
    scope.fire(resultRun, null);
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(commandBar).open, isFalse);
    slow.ready.complete(const IListConst(["rst moto"]));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(commandBar).open, isFalse);
  });
}

class _Echo implements Suggester {
  final asked = <String>[];

  @override
  Future<IList<String>> suggest(String query) async {
    asked.add(query);
    return ["$query more"].toIList();
  }
}

void suggestionTests() {
  test("the bar finds the window's tabs in the core", () async {
    final port = FixedCore(
      Fixture.home(
        today: IList([
          core.Item.tab(
            Fixture.tab("t", "https://r.example/").titled("Rust book"),
          ),
        ]),
      ),
    );
    final scope = Scope(
      overrides: {
        host.overrideWith(Store<SidebarHost>.accum((_) => _Host())),
        suggester.overrideWith(Store<Suggester>.accum((_) => _Echo())),
        corePort.overrideWith(Store<CorePort>.accum((_) => port)),
      },
    )..read(commandBar);
    await scope.fire(windowShown, "home").settled;
    scope.fire(commandBarOpened, (query: null, standalone: false));
    await Future<void>.delayed(Duration.zero);
    scope.fire(queryTyped, "rust");
    await pumpEventQueue();
    final results = scope.read(commandBar).results;
    expect(results.where((r) => r.kind == ResultKind.tab).map((r) => r.id), [
      "tab:t",
    ]);
    expect(
      results.where((r) => r.kind == ResultKind.suggestion).map((r) => r.title),
      ["rust more"],
    );
  });
}
