import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:molt/molt.dart";
import "package:shell/app/theme.dart";
import "package:shell/core/core_port.dart";
import "package:shell/update/model/standing.dart";
import "package:shell/update/store/updater.dart";
import "package:shell/update/store/updating.dart";
import "package:shell/update/widget/update_notice.dart";
import "package:sickle_core/sickle_core.dart" as core;

import "support/core_fixture.dart";

const _release = Release(
  build: 2,
  version: "2",
  file: "sickle-macos.zip",
  size: 1,
  newer: true,
);

const _away = Standing();

class _Mac {
  _Mac() : idle = 3600, installs = 0, allowed = true {
    const channel = MethodChannel("molt");
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(
            channel,
            (call) async => switch (call.method) {
              "idle" => idle,
              "install" => ++installs > 0,
              "restart" => null,
              _ => throw MissingPluginException(),
            },
          );
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      scope.dispose();
    });
    scope
      ..read(standing)
      ..read(consent)
      ..read(following)
      ..fire(updatesFollowed, null);
  }

  double idle;
  int installs;
  Standing now = _away;
  bool allowed;

  late final scope = Scope(
    overrides: {
      ...Updating.overrides((
        standing: () async => now,
        allowed: () async => allowed,
      )),
      update.overrideWith(
        Store.accum((ctx) {
          ctx.on(updateWanted).drop((_) async* {
            yield (_) => const Update.installing(release: _release);
            final done = await install();
            yield (_) => done
                ? const Update.current()
                : const Update.available(release: _release);
          });
          return const Update.available(release: _release);
        }),
      ),
    },
  );

  Future<bool> get unattended async {
    await scope.fire(stood, now).settled;
    return scope.read(updateFree) &&
        await scope.read(updateInstaller).unattended();
  }

  Future<bool> install() =>
      scope.read(updateInstaller).install(Uint8List(0), File("release"));

  Widget get sign => Caffeine(
    scopeFactory: (_) => Scope(
      overrides: {
        corePort.overrideWith(
          Store<CorePort>.accum(
            (_) => FixedCore(core.State.empty)..updater = Updater(scope),
          ),
        ),
      },
    ),
    child: MaterialApp(
      theme: sidebarTheme(Palette.standard),
      home: const Scaffold(body: UpdateNotice()),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final reasons = <String, void Function(_Mac)>{
    "somebody was at the Mac": (mac) => mac.idle = 599,
    "the screen is on": (mac) => mac.now = const Standing(watched: true),
    "something plays or asks": (mac) => mac.now = const Standing(busy: true),
    "a download runs": (mac) => mac.now = const Standing(downloads: 1),
    "a private window is open": (mac) =>
        mac.now = const Standing(privateWindows: 1),
    "a Little window is open": (mac) =>
        mac.now = const Standing(littleWindows: 1),
    "a form is half filled": (mac) => mac.now = const Standing(typedPages: 1),
    "a page uses the camera": (mac) =>
        mac.now = const Standing(capturingPages: 1),
  };

  for (final MapEntry(key: why, value: happens) in reasons.entries) {
    test("Sickle is not replaced unasked when $why, not even with the release "
        "already here", () async {
      final mac = _Mac();
      expect(await mac.unattended, isTrue);
      happens(mac);
      expect(await mac.unattended, isFalse);
      expect(await mac.install(), isFalse);
      expect(mac.installs, 0);
    });
  }

  testWidgets("one click installs when nothing is lost by it", (tester) async {
    final mac = _Mac()
      ..idle = 0
      ..now = const Standing(watched: true, busy: true);
    await tester.pumpWidget(mac.sign);
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(mac.installs, 1);
  });

  testWidgets("what would be lost is asked about, and again when there is "
      "more of it by the time the release is here", (tester) async {
    final mac = _Mac()..now = const Standing(watched: true, downloads: 1);
    await tester.pumpWidget(mac.sign);
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(find.text("This stops a download."), findsOneWidget);
    expect(mac.installs, 0);

    mac.now = mac.now.copyWith(privateWindows: 2);
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(
      find.text("This stops a download and closes 2 private windows."),
      findsOneWidget,
    );
    expect(mac.installs, 0);

    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(mac.installs, 1);
  });

  testWidgets("nothing is downloaded until Android lets Sickle install it", (
    tester,
  ) async {
    final phone = _Mac()..allowed = false;
    await tester.pumpWidget(phone.sign);
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(phone.installs, 0);
    phone.allowed = true;
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    expect(phone.installs, 1);
  });

  testWidgets("not now leaves everything as it is", (tester) async {
    final mac = _Mac()..now = const Standing(watched: true, downloads: 1);
    await tester.pumpWidget(mac.sign);
    await tester.tap(find.text("Update"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Not now"));
    await tester.pumpAndSettle();
    expect(find.text("A new Sickle is out"), findsOneWidget);
    expect(mac.installs, 0);
  });
}
