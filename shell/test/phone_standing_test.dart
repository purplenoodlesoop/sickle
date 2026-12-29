import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:molt/molt.dart";
import "package:shell/core/core_session.dart";
import "package:shell/mobile/store/standing.dart";
import "package:shell/update/store/updating.dart";
import "package:sickle_core/sickle_core.dart" as core;

class _Phone {
  _Phone() : session = _session() {
    const channel = MethodChannel("molt");
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(
            channel,
            (call) async => switch (call.method) {
              "install" => ++_installs > 0,
              _ => throw MissingPluginException(),
            },
          );
    session.start();
    session.scope.read(holds);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await session.stop();
    });
  }

  static CoreSession _session() => CoreSession(
    const core.NoEngine(),
    phone: true,
    updates: Updating.known(phoneStanding, allowed: () async => true),
  );

  final CoreSession session;
  var _installs = 0;

  Scope get scope => session.scope;

  Future<void> page(core.PageFacts facts) => session.report(
    core.NativeFacts(
      pages: IMap({"page": facts}),
      playing: [if (facts.audible) "page"].lock,
    ),
  );

  Future<void> hold(Hold by, {required bool on}) =>
      scope.fire(held, (by: by, on: on)).settled;

  Future<bool> get replaced async {
    final before = _installs;
    final done = await scope
        .read(updateInstaller)
        .installSilently(Uint8List(0), File("release"));
    expect(_installs - before, done ? 1 : 0);
    expect(scope.read(updateFree), done);
    return done;
  }
}

typedef _Reason = ({
  Future<void> Function(_Phone) comes,
  Future<void> Function(_Phone) goes,
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> quiet(_Phone phone) => phone.page(const core.PageFacts());
  final private = core.Space.incognito("private").copyWith(
    today: [
      core.Item.tab(core.Tab.opened(id: "t", url: "", at: DateTime(2026))),
    ].lock,
  );

  final reasons = <String, _Reason>{
    "a page plays": (
      comes: (phone) => phone.page(const core.PageFacts(audible: true)),
      goes: quiet,
    ),
    "something is typed and not sent": (
      comes: (phone) => phone.page(const core.PageFacts(typed: true)),
      goes: quiet,
    ),
    "a page uses the microphone": (
      comes: (phone) => phone.page(const core.PageFacts(capturing: true)),
      goes: quiet,
    ),
    "a private tab is open": (
      comes: (phone) => phone.scope.fire(core.spaceCreated, private).settled,
      goes: (phone) => phone.scope.fire(core.spaceRemoved, private.id).settled,
    ),
    for (final by in Hold.values)
      "of ${by.name}": (
        comes: (phone) => phone.hold(by, on: true),
        goes: (phone) => phone.hold(by, on: false),
      ),
  };

  for (final MapEntry(key: why, value: reason) in reasons.entries) {
    test("the phone's Sickle is not replaced while $why, "
        "and is after that", () async {
      final phone = _Phone();
      expect(await phone.replaced, isTrue);
      await reason.comes(phone);
      expect(await phone.replaced, isFalse);
      await reason.goes(phone);
      expect(await phone.replaced, isTrue);
    });
  }
}
