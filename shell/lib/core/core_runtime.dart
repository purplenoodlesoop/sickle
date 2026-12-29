import "dart:async";
import "dart:convert";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/core/core_event.dart";
import "package:shell/core/core_session.dart";
import "package:shell/update/model/standing.dart";
import "package:shell/update/store/updating.dart";
import "package:sickle_core/sickle_core.dart" as core;

class SwiftEngine implements core.Engine {
  const SwiftEngine(this.host);

  final CoreHost host;

  @override
  Future<void> navigate(String tab, String url) => host.navigate(tab, url);

  @override
  Future<void> recreate(String tab) => host.recreate(tab);

  @override
  Future<void> reblock(String? tab) => host.reblock(tab);
}

extension on WindowStanding {
  Standing get model => Standing(
    watched: watched,
    busy: busy,
    downloads: downloads,
    privateWindows: privateWindows,
    littleWindows: littleWindows,
    typedPages: typedPages,
    capturingPages: capturingPages,
  );
}

class CoreRuntime implements CoreEvents {
  CoreRuntime(this.host)
    : session = CoreSession(
        SwiftEngine(host),
        phone: false,
        updates: Updating.asked((
          standing: () => host.standing().then((now) => now.model),
          allowed: () async => true,
        )),
      );

  final CoreHost host;
  final CoreSession session;
  final Map<String, Object> _published = {};
  Future<void> _queue = Future.value();

  static const loadedConcern = "loaded";

  Scope get scope => session.scope;

  void install() {
    session.start();
    CoreEvents.setUp(this);
    session.updater.follow();
    unawaited(host.ready());
  }

  Future<void> _enqueue(Future<void> Function() work) =>
      _queue = _queue.then((_) => work()).catchError((Object _) {});

  @override
  Future<void> openProfile(String directory) => _enqueue(() async {
    await session.open(
      directory,
      deviceName: Platform.localHostname
          .replaceAll(".local", "")
          .replaceAll("-", " "),
    );
    await _publish(0);
  });

  @override
  Future<void> send(int sequence, String event) => _enqueue(() async {
    try {
      await CoreEvent.of(jsonDecode(event) as Json).fire(scope).settled;
    } finally {
      await _publish(sequence);
    }
  });

  @override
  Future<void> facts(String json) =>
      session.report(core.NativeFacts.fromJson(jsonDecode(json) as Json));

  @override
  void stands(WindowStanding standing) => scope.fire(stood, standing.model);

  @override
  Future<void> flush() => _enqueue(session.flush);

  /// Sends Swift the parts of the state it acts on. History stays in Dart:
  /// nothing in Swift reads it, and a long one sent and decoded on every visit
  /// held up the main thread.
  Future<void> _publish(int sequence) async {
    final state = scope.read(core.world);
    final values = <String, Object>{
      core.ProfileFile.spaces.name: state.spaces,
      core.ProfileFile.favorites.name: state.favorites,
      core.ProfileFile.archive.name: state.archive,
      core.ProfileFile.settings.name: state.settings,
      core.ProfileFile.session.name: state.session,
      core.ProfileFile.shortcuts.name: state.shortcuts,
      core.ProfileFile.rules.name: state.rules,
      loadedConcern: state.loaded,
    };
    final changes = [
      for (final MapEntry(:key, :value) in values.entries)
        if (!identical(_published[key], value) && _published[key] != value)
          CoreChange(concern: key, json: _encode(key, state)),
    ];
    _published.addAll(values);
    await host.update(sequence, changes);
    changes.map((c) => c.concern).forEach(session.noted);
  }

  static String _encode(String concern, core.State state) =>
      concern == loadedConcern
      ? jsonEncode(state.loaded.toList()..sort())
      : jsonEncode(
          core.Profile.jsonOf(core.ProfileFile.values.byName(concern), state),
        );
}
