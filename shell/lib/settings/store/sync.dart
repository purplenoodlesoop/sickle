import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/core/core_port.dart";
import "package:sickle_core/sickle_core.dart" as core;

final syncChanged = Event<core.SyncStatus>();

final codeScanner = Store<Future<String?> Function()?>.accum((_) => null);

final syncStatus = Store<core.SyncStatus>.accum((ctx) {
  final syncer = ctx.read(corePort).syncer;
  final listening = syncer?.status.listen(
    (status) => ctx.fire(syncChanged, status),
  );
  ctx
    ..on(syncChanged).set((status) => status)
    ..on(ctx.dispose).parallel((_) async* {
      await listening?.cancel();
    });
  return syncer?.current ?? const core.SyncStatus.off();
});
