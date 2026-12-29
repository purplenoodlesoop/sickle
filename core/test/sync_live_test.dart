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
}
