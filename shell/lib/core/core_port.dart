import "package:caffeine/caffeine.dart";
import "package:shell/update/store/updater.dart";
import "package:sickle_core/sickle_core.dart" as core;

abstract interface class CorePort {
  core.State get state;

  core.NativeFacts get pageFacts;

  Stream<void> get changes;

  core.Syncer? get syncer;

  Updater? get updater;
}

class NoCore implements CorePort {
  const NoCore();

  @override
  core.State get state => core.State.empty;

  @override
  core.NativeFacts get pageFacts => core.NativeFacts.none;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  core.Syncer? get syncer => null;

  @override
  Updater? get updater => null;
}

final corePort = Store<CorePort>.accum((_) => const NoCore());
