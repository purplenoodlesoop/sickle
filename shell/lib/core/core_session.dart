import "dart:async";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:shell/core/core_port.dart";
import "package:shell/update/model/standing.dart";
import "package:shell/update/store/updater.dart";
import "package:shell/update/store/updating.dart";
import "package:sickle_core/sickle_core.dart" as core;

class CoreSession implements CorePort {
  CoreSession(
    core.Engine engine, {
    required bool phone,
    required Future<Standing> Function(core.State state) standing,
    Future<bool> Function()? installsAllowed,
  }) {
    scope = Scope(
      overrides: {
        core.engine.overrideWith(Store<core.Engine>.accum((_) => engine)),
        ...Updating.overrides((
          standing: () => standing(state),
          allowed: installsAllowed ?? () async => true,
        )),
      },
    );
    updater = Updater(scope);
    syncer = core.Syncer(scope: scope, phone: phone);
  }

  late final Scope scope;

  @override
  late final Updater updater;

  @override
  late final core.Syncer syncer;
  final _activity = StreamController<String>.broadcast(sync: true);
  final _changes = StreamController<void>.broadcast(sync: true);
  final List<StreamSubscription<Object?>> _watching = [];

  Stream<String> get activity => _activity.stream;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  core.State get state => scope.read(core.world);

  @override
  core.NativeFacts get pageFacts => scope.read(core.nativeFacts);

  void start() {
    scope
      ..read(core.nativeFacts)
      ..read(core.world)
      ..read(core.engineCommands)
      ..read(core.saved);
    _watching.addAll([
      scope.stream(core.world).listen((_) => _changes.add(null)),
      scope.stream(core.nativeFacts).listen((_) => _changes.add(null)),
    ]);
  }

  Future<void> open(String directory, {required String deviceName}) async {
    await scope
        .fire(core.profileOpened, core.Profile(Directory(directory)))
        .settled;
    if (scope.read(core.world).spaces.isEmpty) {
      await scope
          .stream(core.world)
          .firstWhere((state) => state.spaces.isNotEmpty)
          .timeout(const Duration(seconds: 20));
    }
    unawaited(
      syncer
          .resume(Directory(directory), deviceName: deviceName)
          .catchError((Object _) {}),
    );
  }

  Future<void> report(core.NativeFacts facts) async {
    await scope.fire(core.factsReported, facts).settled;
    _activity.add("facts");
  }

  Future<void> flush() => scope.fire(core.profileFlushed, null).settled;

  void noted(String concern) => _activity.add(concern);

  Future<void> stop() async {
    await syncer.close();
    for (final watch in _watching) {
      await watch.cancel();
    }
    scope.dispose();
  }
}
