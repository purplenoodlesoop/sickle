import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:isolate";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:grpc/grpc.dart";
import "package:sickle_core/src/browser/stores.dart";
import "package:sickle_core/src/browser/tab_events.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/sync/engine.dart";
import "package:sickle_core/src/sync/ledger.dart";
import "package:sickle_core/src/sync/link.dart";
import "package:sickle_core/src/sync/merging.dart";
import "package:sickle_core/src/sync/mobile.dart";
import "package:sickle_core/src/sync/profile.dart";
import "package:sickle_core/src/sync/projection.dart";
import "package:sickle_core/src/sync/proto/sickle/sync/v1/sync.pb.dart" as wire;
import "package:sickle_core/src/sync/remote.dart";
import "package:sickle_core/src/sync/seal.dart";

final class Syncer {
  Syncer({required this.scope, required this.phone});

  final Scope scope;
  final bool phone;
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
  var _rotating = false;
  var _live = false;
  var _flushing = false;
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
    final remote = Remote(server);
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

  Future<void> unlink(String device) => _rotate(excluding: device);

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
    _profile = profile;
    _keys = await DeviceKeys.restore(base64.decode(profile.seed));
    _remote = Remote(
      Uri.parse(profile.server),
      group: _key.id,
      device: profile.device,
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
        wait = const Duration(seconds: 1);
        _live = true;
        await _watch(generation);
        _live = false;
      } on GrpcError catch (error) {
        _live = false;
        if (generation != _generation) {
          return;
        }
        if (error.code == StatusCode.failedPrecondition &&
            error.message == "moved") {
          await _followMove();
          return;
        }
        if (error.code != StatusCode.outOfRange) {
          _emit(SyncStatus.failed(profile.server, error.message ?? "$error"));
          await Future<void>.delayed(wait);
          wait = wait * 2 > const Duration(seconds: 30)
              ? const Duration(seconds: 30)
              : wait * 2;
        }
      } on Object catch (error) {
        _live = false;
        if (generation != _generation) {
          return;
        }
        _emit(SyncStatus.failed(profile.server, "$error"));
        await Future<void>.delayed(wait);
        wait = wait * 2 > const Duration(seconds: 30)
            ? const Duration(seconds: 30)
            : wait * 2;
      }
    }
  }

  Future<void> _catchUp({bool adopt = true}) async {
    var rotate = false;
    while (true) {
      final pulled = await _remote!.pull(_replica.confirmed.seq);
      if (pulled.hasSnapshot()) {
        final ledger = Ledger.fromJson(
          (jsonDecode(utf8.decode(await _key.open(pulled.snapshot.sealed)))
                  as Map)
              .cast<String, Object?>(),
        );
        _replica = _replica.restarting(ledger);
      }
      _replica = _replica.receiving(await _opened(pulled.changes));
      rotate = rotate || pulled.rotate;
      if (pulled.changes.isEmpty ||
          _replica.confirmed.seq >= pulled.head.toInt()) {
        break;
      }
    }
    if (adopt) {
      _adopt();
    }
    await _save();
    await _compact();
    if (rotate) {
      unawaited(_rotate(excluding: null));
    }
  }

  Future<void> _watch(int generation) async {
    await for (final update in _remote!.watch(_replica.confirmed.seq)) {
      if (generation != _generation) {
        return;
      }
      if (update.changes.isNotEmpty) {
        final opened = await _opened(update.changes);
        final mine = _replica.pending.map((change) => change.id).toSet();
        final echoes = opened.every((step) => mine.contains(step.$2.id));
        _replica = _replica.receiving(opened);
        if (!echoes) {
          _adopt();
        }
        await _save();
        await _compact();
      }
      await _showPeers();
      if (update.rotate) {
        unawaited(_rotate(excluding: null));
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
        unawaited(_flush().catchError((_) {}));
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
    if (_profile == null || scope.read(world).spaces.isEmpty) {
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

  Future<void> _flush() async {
    final remote = _remote;
    final unsent = _replica.unsent;
    if (remote == null || unsent.isEmpty || _flushing) {
      return;
    }
    _flushing = true;
    try {
      final drafts = [
        for (final change in unsent)
          (
            change.id,
            await _key.seal(utf8.encode(jsonEncode(change.toJson()))),
          ),
      ];
      _replica = _replica.sending(unsent.length);
      try {
        await remote.push(drafts);
      } on Object {
        _replica = _replica.resending;
        rethrow;
      } finally {
        await _save();
      }
    } finally {
      _flushing = false;
    }
    if (_live && _replica.unsent.isNotEmpty) {
      await _flush();
    }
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

  Future<void> _rotate({required String? excluding}) async {
    if (_rotating || _profile == null) {
      return;
    }
    _rotating = true;
    try {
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
      final carried = Ledger(
        entries: _replica.confirmed.replaying(_replica.pending).entries,
      );
      await moved.compact(
        0,
        await next.seal(utf8.encode(jsonEncode(carried.toJson()))),
      );
      final notices = <String, List<int>>{
        for (final device in keep)
          device.id: await DeviceKeys.sealFor(device.publicKey, next.bytes),
      };
      try {
        await remote.move(notices);
      } on GrpcError catch (error) {
        if (error.code == StatusCode.failedPrecondition) {
          await _followMove();
          return;
        }
        rethrow;
      }
      await _start(
        profile.copyWith(
          key: next.encoded,
          replica: Replica(confirmed: carried),
          compacted: 0,
        ),
        joining: false,
      );
    } finally {
      _rotating = false;
    }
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
    await _start(
      profile.copyWith(
        key: next.encoded,
        replica: Replica(pending: _replica.pending),
        compacted: 0,
      ),
      joining: false,
    );
  }

  /// Saves the sync profile. Saves asked for while one is under way fold into
  /// the next, and the file is encoded and written on a background isolate,
  /// since a long history makes it several megabytes.
  Future<void> _save() {
    _saveWanted = true;
    return _saving = _saving
        .then((_) async {
          final profile = _profile;
          if (!_saveWanted || profile == null) {
            return;
          }
          _saveWanted = false;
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
