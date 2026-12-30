import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:isolate";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:grpc/grpc.dart";
import "package:sickle_core/gen/sickle/sync/v1/sync.pb.dart" as wire;
import "package:sickle_core/src/browser/stores.dart";
import "package:sickle_core/src/browser/tab_events.dart";
import "package:sickle_core/src/profile/saving.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/sync/engine.dart";
import "package:sickle_core/src/sync/ledger.dart";
import "package:sickle_core/src/sync/link.dart";
import "package:sickle_core/src/sync/merging.dart";
import "package:sickle_core/src/sync/mobile.dart";
import "package:sickle_core/src/sync/profile.dart";
import "package:sickle_core/src/sync/projection.dart";
import "package:sickle_core/src/sync/remote.dart";
import "package:sickle_core/src/sync/seal.dart";

final class Syncer {
  Syncer({
    required this.scope,
    required this.phone,
    this.dial = Remote.dialled,
    this.patience = Remote.usual,
  });

  final Scope scope;
  final bool phone;
  final Dial dial;
  final Duration patience;
  late File _file;
  late String deviceName;
  final _status = StreamController<SyncStatus>.broadcast();
  var _current = const SyncStatus.off();
  SyncProfile? _profile;
  Remote? _remote;
  DeviceKeys? _keys;
  StreamSubscription<State>? _watchingWorld;
  Timer? _recording;
  var _generation = 0;
  var _ready = false;
  Future<void>? _rotating;
  var _live = false;
  var _adopting = 0;
  Future<void>? _flushing;
  var _line = Completer<Object>();
  var _saveWanted = false;
  Object? _recordedFrom;
  GroupKey? _groupKey;
  Future<void> _saving = Future.value();

  SyncStatus get current => _current;

  Stream<SyncStatus> get status => _status.stream;

  GroupKey get _key {
    final encoded = _profile!.key;
    final known = _groupKey;
    if (known != null && known.encoded == encoded) {
      return known;
    }
    return _groupKey = GroupKey.decode(encoded);
  }

  Future<void> resume(Directory profile, {required String deviceName}) async {
    _file = File("${profile.path}/sync.json");
    this.deviceName = deviceName;
    if (!_file.existsSync()) {
      return;
    }
    final saved = SyncProfile.fromJson(
      (jsonDecode(await _file.readAsString()) as Map).cast<String, Object?>(),
    );
    await _start(saved, joining: false);
  }

  Future<void> begin(Uri server) async {
    final keys = await DeviceKeys.generate();
    final profile = SyncProfile(
      server: server.toString(),
      key: GroupKey.generate().encoded,
      device: Box.random(12).hex,
      seed: base64.encode(keys.seed),
      name: deviceName,
    );
    if (phone) {
      await _mobilise();
    }
    await _start(profile, joining: false);
  }

  Future<void> linkWithCode(String text) async {
    final code = LinkCode.parse(text);
    if (code == null) {
      throw const FormatException("not a Sickle link code");
    }
    await _join(code.server, GroupKey.decode(code.key));
  }

  Future<void> linkWithPin(Uri server, String pin) async {
    final remote = Remote(server, dial: dial, patience: patience);
    try {
      final key = await Linking(remote).join(pin);
      await _join(server, key);
    } finally {
      await remote.close();
    }
  }

  Future<LinkOffer> offer() async {
    final remote = _remote!;
    final profile = _profile!;
    final opened = await remote.open();
    final pin = Linking.newPin();
    unawaited(
      Linking(remote)
          .offer(slot: opened.slot, pin: pin, key: _key, until: opened.expires)
          .catchError((_) {}),
    );
    return LinkOffer(
      pin: pin,
      code: LinkCode(server: Uri.parse(profile.server), key: profile.key).text,
      expires: opened.expires,
    );
  }

  Future<void> unlink(String device) async {
    await _rotating?.catchError((Object _) {});
    await _rotate(excluding: device);
  }

  Future<void> stop() async {
    final remote = _remote;
    final profile = _profile;
    if (remote != null && profile != null) {
      await remote.leave(profile.device).catchError((Object _) {});
    }
    await _forget(note: null);
  }

  Future<void> close() async {
    await _halt();
    await _saving;
    await _status.close();
  }

  Future<void> _join(Uri server, GroupKey key) async {
    final keys = await DeviceKeys.generate();
    final profile = SyncProfile(
      server: server.toString(),
      key: key.encoded,
      device: Box.random(12).hex,
      seed: base64.encode(keys.seed),
      name: deviceName,
    );
    await _start(profile, joining: true);
  }

  Future<void> _start(SyncProfile profile, {required bool joining}) async {
    await _halt();
    final generation = ++_generation;
    _profile = profile.copyWith(replica: profile.replica.tidy);
    _keys = await DeviceKeys.restore(base64.decode(profile.seed));
    _remote = Remote(
      Uri.parse(profile.server),
      group: _key.id,
      device: profile.device,
      dial: dial,
      patience: patience,
    );
    _ready = !joining;
    await _save();
    _watchingWorld = scope.stream(world).listen((_) => _scheduleRecord());
    if (_ready) {
      _record();
    }
    unawaited(_run(generation, joining: joining));
  }

  Future<void> _halt() async {
    _generation += 1;
    _live = false;
    _recordedFrom = null;
    _recording?.cancel();
    await _watchingWorld?.cancel();
    _watchingWorld = null;
    if (!_line.isCompleted) {
      _line.complete("this device closed it");
    }
    await _remote?.close();
    _remote = null;
  }

  Future<void> _forget({required String? note}) async {
    await _halt();
    _profile = null;
    _keys = null;
    await _saving;
    if (_file.existsSync()) {
      await _file.delete();
    }
    _emit(SyncStatus.off(note: note));
  }

  void _emit(SyncStatus status) {
    if (_status.isClosed) {
      return;
    }
    _current = status;
    _status.add(status);
  }

  Future<void> _run(int generation, {required bool joining}) async {
    var wait = const Duration(seconds: 1);
    var joined = !joining;
    while (generation == _generation) {
      final profile = _profile!;
      try {
        _emit(SyncStatus.working(profile.server));
        await _flushing?.catchError((Object _) {});
        await _remote!.join(
          profile.device,
          _keys!.publicKey,
          await _key.seal(utf8.encode(profile.name)),
        );
        await _catchUp(adopt: joined);
        if (!joined) {
          await _unite();
          joined = true;
        }
        await _flush();
        await _showPeers();
        if (generation != _generation) {
          return;
        }
        wait = const Duration(seconds: 1);
        _line = Completer();
        _live = true;
        await _watch(generation);
        _live = false;
      } on Object catch (error) {
        _live = false;
        if (generation != _generation) {
          return;
        }
        final failure = error.isMoved ? await _followed() : error;
        if (generation != _generation) {
          return;
        }
        if (failure == null || failure.isBehindASnapshot) {
          continue;
        }
        final said = failure is GrpcError ? failure.message : null;
        _emit(SyncStatus.failed(profile.server, said ?? "$failure"));
        _reconnect();
        await Future<void>.delayed(wait);
        wait = wait * 2 > const Duration(seconds: 30)
            ? const Duration(seconds: 30)
            : wait * 2;
      }
    }
  }

  /// The group has another key now, from this device or from another one. An
  /// error on the way there is one like any other, after which the loop tries
  /// again.
  Future<Object?> _followed() async {
    try {
      await (_rotating ?? _followMove());
      return null;
    } on Object catch (error) {
      return error;
    }
  }

  /// What a stream holds that nobody reads any more can keep every answer from
  /// coming over a connection, so an attempt that failed is not made again over
  /// the same one.
  void _reconnect() {
    final former = _remote;
    _remote = former?.anew;
    unawaited(former?.close());
  }

  Future<void> _catchUp({bool adopt = true}) async {
    if (await _pull(adopt: adopt)) {
      _rotateUnasked();
    }
    await _take((replica) => replica.settled, adopt: adopt);
    await _save();
    await _compact();
  }

  /// Takes in all that the relay has, and says whether it asks for a new key.
  Future<bool> _pull({required bool adopt}) async {
    var rotate = false;
    while (true) {
      final pulled = await _remote!.pull(_replica.confirmed.seq);
      final snapshot = pulled.hasSnapshot()
          ? Ledger.fromJson(
              (jsonDecode(utf8.decode(await _key.open(pulled.snapshot.sealed)))
                      as Map)
                  .cast<String, Object?>(),
            )
          : null;
      final changes = await _opened(pulled.changes);
      await _take(
        (replica) => (snapshot == null ? replica : replica.restarting(snapshot))
            .receiving(changes),
        adopt: adopt,
      );
      rotate = rotate || pulled.rotate;
      if (pulled.changes.isEmpty ||
          _replica.confirmed.seq >= pulled.head.toInt()) {
        return rotate;
      }
    }
  }

  /// What was changed here is recorded, and then what came from there adopted.
  /// Until the state has it, nothing more is recorded: what came would be taken
  /// for something that was undone here.
  Future<void> _take(
    Replica Function(Replica) change, {
    required bool adopt,
  }) async {
    if (_ready) {
      _record();
    }
    _replica = change(_replica);
    if (!adopt) {
      return;
    }
    _adopting += 1;
    try {
      _adopt();
      await Future<void>.delayed(Duration.zero);
    } finally {
      _adopting -= 1;
    }
    _scheduleRecord();
  }

  Future<void> _watch(int generation) async {
    final updates = _remote!.watch(_replica.confirmed.seq, until: _line.future);
    await for (final update in updates) {
      if (generation != _generation) {
        return;
      }
      if (update.changes.isNotEmpty) {
        final opened = await _opened(update.changes);
        final mine = _replica.pending.map((change) => change.id).toSet();
        final echoes = opened.every((step) => mine.contains(step.$2.id));
        await _take((replica) => replica.receiving(opened), adopt: !echoes);
        await _save();
        await _compact();
        _flushOnTheLine();
      }
      await _showPeers();
      if (update.rotate) {
        _rotateUnasked();
      }
    }
  }

  Future<List<(int, Change)>> _opened(List<wire.Change> changes) async => [
    for (final change in changes)
      (
        change.seq.toInt(),
        Change.fromJson(
          (jsonDecode(utf8.decode(await _key.open(change.sealed))) as Map)
              .cast<String, Object?>(),
        ),
      ),
  ];

  Replica get _replica => _profile!.replica;

  set _replica(Replica next) => _profile = _profile!.copyWith(replica: next);

  void _adopt() {
    final adopted = scope.read(world).adopting(_replica.view.rebuilt);
    scope.fire(stateSynced, adopted);
  }

  Future<void> _unite() async {
    final local = scope.read(world);
    final shared = _replica.view.rebuilt;
    final known = shared.spaces.map((s) => s.id).toISet();
    final favorites = shared.favorites.map((t) => t.id).toISet();
    final united = local
        .adopting(shared)
        .copyWith(
          spaces: local
              .adopting(shared)
              .spaces
              .addAll(
                local.spaces.where(
                  (s) => !s.isPrivate && !known.contains(s.id),
                ),
              ),
          favorites: shared.favorites.addAll(
            local.favorites.where((t) => !favorites.contains(t.id)),
          ),
        );
    final next = phone ? united.mobilised(newId: Box.random(8).hex) : united;
    await scope.fire(stateSynced, next).settled;
    _ready = true;
    _record();
  }

  Future<void> _mobilise() => scope
      .fire(stateSynced, scope.read(world).mobilised(newId: Box.random(8).hex))
      .settled;

  void _scheduleRecord() {
    if (!_ready || identical(_inputs, _recordedFrom)) {
      return;
    }
    _recording?.cancel();
    _recording = Timer(const Duration(milliseconds: 600), () {
      _record();
      if (_live) {
        _flushOnTheLine();
      }
    });
  }

  /// The parts of the state that are synced, as one value that stays the same
  /// object while none of them changes: a page loading or a tab being selected
  /// changes the state without changing anything another device sees.
  Object get _inputs {
    final state = scope.read(world);
    final now = (
      state.spaces,
      state.favorites,
      state.archive,
      state.rules,
      state.history,
    );
    final last = _recordedFrom;
    if (last is (Object, Object, Object, Object, Object) &&
        identical(last.$1, now.$1) &&
        identical(last.$2, now.$2) &&
        identical(last.$3, now.$3) &&
        identical(last.$4, now.$4) &&
        identical(last.$5, now.$5)) {
      return last;
    }
    return now;
  }

  void _record() {
    if (_profile == null || _adopting > 0 || scope.read(world).spaces.isEmpty) {
      return;
    }
    _recordedFrom = _inputs;
    final (next, made) = _replica.recording(
      scope.read(world).shared,
      () => Box.random(12).hex,
    );
    if (made.isNotEmpty) {
      _replica = next;
      unawaited(_save());
    }
  }

  /// Sends what waits, a page at a time, so that a long absence does not have
  /// to arrive within one call's deadline. What the relay took stays with it
  /// when the connection breaks.
  Future<void> _flush() {
    if (_flushing case final running?) {
      return running;
    }
    final remote = _remote;
    if (remote == null || _replica.unsent.isEmpty) {
      return Future.value();
    }
    return _flushing = _send(remote);
  }

  Future<void> _send(Remote remote) async {
    try {
      while (identical(remote, _remote)) {
        final page = _page(_replica.unsent);
        if (page.isEmpty) {
          return;
        }
        final key = _key;
        _replica = _replica.sending(page.map((draft) => draft.change));
        await remote.push([
          for (final (:change, :text) in page)
            (change.id, await key.seal(text)),
        ]);
      }
    } finally {
      _flushing = null;
      unawaited(_save());
    }
  }

  static const _pageLength = 200;
  static const _pageBytes = 256 * 1024;

  static List<({Change change, List<int> text})> _page(
    Iterable<Change> unsent,
  ) {
    final page = <({Change change, List<int> text})>[];
    var bytes = 0;
    for (final change in unsent.take(_pageLength)) {
      final text = utf8.encode(jsonEncode(change.toJson()));
      bytes += text.length;
      if (page.isNotEmpty && bytes > _pageBytes) {
        break;
      }
      page.add((change: change, text: text));
    }
    return page;
  }

  /// While the line is open: when a page does not arrive, only a new line tells
  /// what did.
  void _flushOnTheLine() {
    final line = _line;
    unawaited(
      _flush().catchError((Object error) {
        if (!line.isCompleted) {
          line.complete(error);
        }
      }),
    );
  }

  Future<void> _compact() async {
    final profile = _profile!;
    final at = _replica.confirmed.seq;
    if (at - profile.compacted < 400) {
      return;
    }
    try {
      await _remote!.compact(
        at,
        await _key.seal(utf8.encode(jsonEncode(_replica.confirmed.toJson()))),
      );
      _profile = _profile!.copyWith(compacted: at);
      await _save();
    } on GrpcError {
      _profile = _profile!.copyWith(compacted: at);
    }
  }

  Future<void> _showPeers() async {
    final profile = _profile;
    final remote = _remote;
    if (profile == null || remote == null) {
      return;
    }
    final devices = await remote.devices();
    final peers = <Peer>[];
    for (final device in devices) {
      final String name;
      try {
        name = utf8.decode(await _key.open(device.sealedName));
      } on Object {
        continue;
      }
      peers.add(
        Peer(
          id: device.id,
          name: name,
          lastSeen: DateTime.fromMillisecondsSinceEpoch(
            device.lastSeenMs.toInt(),
          ),
          me: device.id == profile.device,
        ),
      );
    }
    _emit(SyncStatus.live(profile.server, peers.lock));
  }

  /// A device has left, and any of the others may make the new key.
  void _rotateUnasked() =>
      unawaited(_rotate(excluding: null).catchError((Object _) {}));

  Future<void> _rotate({required String? excluding}) =>
      _profile == null ? Future.value() : _rotating ??= _movingOn(excluding);

  Future<void> _movingOn(String? excluding) async {
    try {
      while (_profile != null && !await _movedOn(excluding)) {
        await _pull(adopt: _ready);
      }
    } finally {
      _rotating = null;
    }
  }

  /// False when a change came to the group that the next one would not have.
  Future<bool> _movedOn(String? excluding) async {
    final profile = _profile!;
    final remote = _remote!;
    final keep = (await remote.devices()).where((d) => d.id != excluding);
    final next = GroupKey.generate();
    final moved = remote.withGroup(next.id);
    await moved.join(
      profile.device,
      _keys!.publicKey,
      await next.seal(utf8.encode(profile.name)),
    );
    final carried = _replica.carried;
    final after = _replica.confirmed.seq;
    await moved.compact(
      0,
      await next.seal(utf8.encode(jsonEncode(carried.toJson()))),
    );
    final notices = <String, List<int>>{
      for (final device in keep)
        device.id: await DeviceKeys.sealFor(device.publicKey, next.bytes),
    };
    try {
      await remote.move(notices, after: after);
    } on GrpcError catch (error) {
      if (error.code == StatusCode.aborted) {
        return false;
      }
      if (!error.isMoved) {
        rethrow;
      }
      await _followMove();
      return true;
    }
    await _start(
      profile.copyWith(
        key: next.encoded,
        replica: Replica(confirmed: carried),
        compacted: 0,
      ),
      joining: false,
    );
    return true;
  }

  Future<void> _followMove() async {
    final profile = _profile;
    final remote = _remote;
    final keys = _keys;
    if (profile == null || remote == null || keys == null) {
      return;
    }
    final sealed = await remote.notice(profile.device);
    if (sealed == null) {
      await _forget(note: "This device was unlinked");
      return;
    }
    final next = GroupKey(await keys.openSealed(sealed));
    if (_ready) {
      _record();
    }
    await _start(
      profile.copyWith(
        key: next.encoded,
        replica: _replica.following,
        compacted: 0,
      ),
      joining: false,
    );
  }

  /// Saves the sync profile, once the state that goes with it is saved: with
  /// an older state beside it, Sickle would take what came last from the others
  /// for something that was undone here. Saves asked for while one is under way
  /// fold into the next, and the file is encoded and written on a background
  /// isolate, since a long history makes it several megabytes.
  Future<void> _save() {
    _saveWanted = true;
    return _saving = _saving
        .then((_) async {
          final profile = _profile;
          if (!_saveWanted || profile == null) {
            return;
          }
          _saveWanted = false;
          await scope.fire(profileFlushed, null).settled;
          await _write(_file.path, profile);
        })
        .catchError((Object _) {});
  }

  static Future<void> _write(String path, SyncProfile profile) =>
      Isolate.run(() {
        File("$path.tmp")
          ..writeAsStringSync(jsonEncode(profile.toJson()))
          ..renameSync(path);
      });
}

extension on Object {
  /// The group has another key by now.
  bool get isMoved => switch (this) {
    GrpcError(code: StatusCode.failedPrecondition, message: "moved") => true,
    _ => false,
  };

  bool get isBehindASnapshot => switch (this) {
    GrpcError(code: StatusCode.outOfRange) => true,
    _ => false,
  };
}
