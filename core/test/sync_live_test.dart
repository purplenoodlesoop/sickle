import "dart:async";
import "dart:io";

import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

final server = Platform.environment["SICKLE_SYNC_SERVER"];

Future<void> eventually(
  bool Function() check, [
  Object? Function()? describe,
]) async {
  final note = describe;
  final until = DateTime.now().add(const Duration(seconds: 20));
  while (!check()) {
    if (DateTime.now().isAfter(until)) {
      throw TimeoutException("condition never held: ${note?.call()}");
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<(Syncer, Directory)> device(
  String name,
  State initial, {
  bool phone = false,
}) async {
  final scope = await browsing(initial);
  final folder = await Directory.systemTemp.createTemp("sickle-$name");
  final syncer = Syncer(scope: scope, phone: phone);
  await syncer.resume(folder, deviceName: name);
  return (syncer, folder);
}

void main() {
  test(
    "two devices link by PIN, share edits both ways and unlink",
    () async {
      final address = Uri.parse(server!);
      final (mac, _) = await device(
        "Mac",
        State.initial(home).opening(tab("from-mac"), home, select: true),
      );
      await mac.begin(address);
      await eventually(() => mac.current is SyncLive);
      final offer = await mac.offer();
      final (phone, phoneFolder) = await device(
        "Phone",
        State.initial(
          "phone-home",
        ).opening(tab("from-phone"), "phone-home", select: true),
        phone: true,
      );
      await phone.linkWithPin(address, offer.pin);
      await eventually(() => phone.current is SyncLive, () => phone.current);
      await eventually(() => phone.scope.read(world).tab("from-mac") != null);
      await eventually(() => mac.scope.read(world).tab("from-phone") != null);
      expect(
        phone.scope.read(world).spaces.map((s) => s.name),
        contains("Mobile"),
      );
      await phone.scope.fire(tabOpened, (
        tab: tab("later"),
        space: phone.scope.read(world).spaces.first.id,
        select: false,
      )).settled;
      await eventually(() => mac.scope.read(world).tab("later") != null);
      await eventually(() => (mac.current as SyncLive).peers.length == 2);
      final phoneId = (mac.current as SyncLive).peers
          .firstWhere((p) => !p.me)
          .id;
      await mac.unlink(phoneId);
      await eventually(() => phone.current is SyncOff);
      expect((phone.current as SyncOff).note, "This device was unlinked");
      expect(File("${phoneFolder.path}/sync.json").existsSync(), isFalse);
      await eventually(() => mac.current is SyncLive);
      await mac.close();
      await phone.close();
    },
    skip: server == null ? "set SICKLE_SYNC_SERVER to run" : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  group(
    "after an unlink",
    skip: server == null ? "set SICKLE_SYNC_SERVER to run" : false,
    () {
      late Syncer mac;
      late Syncer leaving;

      Future<Syncer> joining(String name) async {
        final (syncer, _) = await device(name, State.initial("$name-home"));
        await syncer.linkWithCode((await mac.offer()).code);
        await eventually(
          () => syncer.current is SyncLive,
          () => syncer.current,
        );
        return syncer;
      }

      Future<void> unlinked() async {
        List<Peer> peers() => switch (mac.current) {
          SyncLive(:final peers) => peers.unlock,
          _ => const [],
        };
        await eventually(() => peers().any((peer) => peer.name == "Leaving"));
        await mac.unlink(
          peers().firstWhere((peer) => peer.name == "Leaving").id,
        );
        await eventually(
          () => mac.current is SyncLive && leaving.current is SyncOff,
        );
      }

      String? titled(Syncer syncer, String id) =>
          syncer.scope.read(world).tab(id)?.title;

      setUp(() async {
        mac = (await device(
          "Mac",
          State.initial(home)
              .opening(tab("kept"), home, select: true)
              .opening(tab("closed"), home, select: false),
        )).$1;
        await mac.begin(Uri.parse(server!));
        await eventually(() => mac.current is SyncLive);
        leaving = await joining("Leaving");
      });

      tearDown(() async {
        await mac.close();
        await leaving.close();
      });

      test("a new device gets all that was there before", () async {
        await unlinked();
        final fresh = await joining("Fresh");
        await eventually(() => titled(fresh, "kept") != null);
        expect(titled(fresh, "closed"), isNotNull);
        await fresh.close();
      });

      test("a device that was away meanwhile takes what the others did, and "
          "undoes none of it", () async {
        final (away, folder) = await device("Away", State.initial("away-home"));
        await away.linkWithCode((await mac.offer()).code);
        await eventually(() => titled(away, "closed") != null);
        await away.close();
        await mac.scope.fire(tabTitled, (id: "kept", title: "New")).settled;
        await mac.scope.fire(tabRemoved, "closed").settled;
        await unlinked();
        await away.scope.open("made-away");

        final back = Syncer(scope: away.scope, phone: false);
        await back.resume(folder, deviceName: "Away");
        await eventually(() => titled(mac, "made-away") != null);
        await eventually(() => titled(back, "kept") == "New");
        for (final one in [mac, back]) {
          expect(titled(one, "kept"), "New");
          expect(titled(one, "closed"), isNull);
        }
        expect(
          back.scope.read(world).shared.unlock,
          mac.scope.read(world).shared.unlock,
        );
        await back.close();
      });
    },
  );
}
