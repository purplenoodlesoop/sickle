import "dart:async";
import "dart:io";
import "dart:math";

import "package:fixnum/fixnum.dart";
import "package:grpc/grpc.dart";
import "package:sickle_core/gen/sickle/sync/v1/sync.pbgrpc.dart";
import "package:sickle_core/sickle_core.dart" hide Change;
import "package:test/test.dart";

import "support.dart";

class _Group {
  final log = <Change>[];
  final watching = <(String, StreamController<WatchResponse>)>[];
  final devices = <String, Device>{};
  Snapshot? snapshot;
  Map<String, List<int>>? notices;
}

/// A relay whose line breaks when it is told to.
class _Relay extends SyncServiceBase {
  final _groups = <String, _Group>{};

  /// Runs before a group moves on.
  Future<void> Function()? moves;

  /// So many calls for the next key fail.
  // ignore: omit_obvious_property_types
  int noticesLost = 0;

  /// News are slow to reach this device.
  String? deaf;

  _Group _of(ServiceCall call) {
    final group = _groups.putIfAbsent(
      call.clientMetadata!["authorization"]!,
      _Group.new,
    );
    if (group.notices != null) {
      throw const GrpcError.failedPrecondition("moved");
    }
    return group;
  }

  List<Change> get _log => _groups.values.first.log;
  final pages = <int>[];

  /// After so many pages the line breaks, once, with the page taken or not.
  ({int after, bool taken})? breaks;

  Future<Uri> serve() async {
    final server = Server.create(services: [this]);
    await server.serve(address: InternetAddress.loopbackIPv4, port: 0);
    addTearDown(server.shutdown);
    return Uri.parse("http://127.0.0.1:${server.port}");
  }

  @override
  Future<PushResponse> push(ServiceCall call, PushRequest request) async {
    final ends = switch (breaks) {
      final now? when now.after == pages.length => now,
      _ => null,
    };
    if (ends == null || ends.taken) {
      _take(_of(call), request.drafts);
    }
    if (ends != null) {
      breaks = null;
      throw const GrpcError.unavailable("the line broke");
    }
    return PushResponse(head: Int64(_of(call).log.length));
  }

  void _take(_Group group, List<Draft> drafts) {
    pages.add(drafts.length);
    final _Group(:log, :watching) = group;
    final known = {for (final change in log) change.id};
    final fresh = [
      for (final draft in drafts)
        if (!known.contains(draft.id)) draft,
    ];
    final numbered = [
      for (final (index, draft) in fresh.indexed)
        Change(
          seq: Int64(log.length + index + 1),
          id: draft.id,
          sealed: draft.sealed,
        ),
    ];
    log.addAll(numbered);
    for (final (_, device) in watching.where((one) => one.$1 != deaf)) {
      device.add(WatchResponse(changes: numbered));
    }
  }

  @override
  Stream<WatchResponse> watch(ServiceCall call, WatchRequest request) {
    final group = _of(call);
    // It ends with the server.
    // ignore: close_sinks
    final device = StreamController<WatchResponse>()
      ..add(WatchResponse(changes: group.log.skip(request.after.toInt())));
    group.watching.add((call.clientMetadata!["sickle-device"] ?? "", device));
    return device.stream;
  }

  @override
  Future<PullResponse> pull(ServiceCall call, PullRequest request) async {
    final group = _of(call);
    final after = request.after.toInt();
    return PullResponse(
      snapshot: after < 0 ? group.snapshot : null,
      changes: group.log.skip(max(0, after)).take(request.limit),
      head: Int64(group.log.length),
    );
  }

  @override
  Future<JoinResponse> join(ServiceCall call, JoinRequest request) async {
    _of(call).devices[request.device.id] = request.device;
    return JoinResponse();
  }

  @override
  Future<DevicesResponse> devices(
    ServiceCall call,
    DevicesRequest request,
  ) async => DevicesResponse(devices: _of(call).devices.values);

  @override
  Future<OpenResponse> open(ServiceCall call, OpenRequest request) async =>
      OpenResponse(slot: "slot");

  @override
  Future<CompactResponse> compact(
    ServiceCall call,
    CompactRequest request,
  ) async {
    if (request.snapshot.seq != 0) {
      throw const GrpcError.invalidArgument("it keeps every change");
    }
    _of(call).snapshot = request.snapshot;
    return CompactResponse();
  }

  @override
  Future<MoveResponse> move(ServiceCall call, MoveRequest request) async {
    final group = _of(call);
    final before = moves;
    moves = null;
    await before?.call();
    if (request.hasAfter() && request.after < group.log.length) {
      throw const GrpcError.aborted("more has come");
    }
    group.notices = {
      for (final notice in request.notices) notice.deviceId: notice.sealedKey,
    };
    for (final (_, device) in group.watching) {
      device.addError(const GrpcError.failedPrecondition("moved"));
    }
    return MoveResponse();
  }

  @override
  Future<NoticeResponse> notice(ServiceCall call, NoticeRequest request) async {
    if (noticesLost > 0) {
      noticesLost -= 1;
      throw const GrpcError.unavailable("the line broke");
    }
    final group = _groups[call.clientMetadata!["authorization"]]!;
    return switch (group.notices?[request.deviceId]) {
      final key? => NoticeResponse(sealedKey: key),
      null => throw const GrpcError.notFound("no notice for this device"),
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const GrpcError.unimplemented();
}

Future<void> _until(bool Function() holds) async {
  final patience = Stopwatch()..start();
  while (!holds()) {
    expect(patience.elapsed, lessThan(const Duration(seconds: 20)));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<Syncer> _device(
  String name,
  State initial, {
  Dial dial = Remote.dialled,
  Duration patience = Remote.usual,
}) async {
  final folder = await Directory.systemTemp.createTemp("sickle-$name");
  final syncer = Syncer(
    scope: await browsing(initial),
    phone: false,
    dial: dial,
    patience: patience,
  );
  await syncer.resume(folder, deviceName: name);
  addTearDown(() async {
    await syncer.close();
    await folder.delete(recursive: true);
  });
  return syncer;
}

int _visits(Syncer syncer) => syncer.scope.read(world).history.length;

void main() {
  const many = 1500;
  final long = List.generate(many, (i) => i).fold(
    State.initial(home),
    (state, i) => state.visiting(
      "$url$i",
      title: "Visit $i",
      at: now.add(Duration(minutes: i)),
    ),
  );

  final lines = <String, ({int after, bool taken})?>{
    "over a line that holds": null,
    "though the line breaks before a page is taken": (after: 3, taken: false),
    "though the line breaks after a page is taken": (after: 3, taken: true),
  };
  for (final MapEntry(key: how, value: breaks) in lines.entries) {
    test("a pile larger than a page arrives, $how", () async {
      final relay = _Relay()..breaks = breaks;
      final address = await relay.serve();
      final mac = await _device("Mac", long);
      await mac.begin(address);
      await _until(() => mac.current is SyncLive);
      expect(relay.pages.length, greaterThan(5));
      expect(relay.pages, everyElement(lessThanOrEqualTo(200)));
      final ids = relay._log.map((change) => change.id);
      expect(ids.toSet().length, ids.length);
      expect(ids.length, lessThan(many + 20));

      final other = await _device("Other", State.initial("else"));
      await other.linkWithCode((await mac.offer()).code);
      await _until(() => other.current is SyncLive);
      expect(_visits(other), many);
    });
  }

  test("a line that breaks while it is in use mends itself, and what was made "
      "meanwhile arrives", () async {
    final relay = _Relay();
    final address = await relay.serve();
    final mac = await _device("Mac", State.initial(home));
    await mac.begin(address);
    await _until(() => mac.current is SyncLive);
    relay.breaks = (after: relay.pages.length, taken: false);
    await mac.scope.open("a");
    await _until(() => relay.breaks == null);
    final before = relay._log.length;
    await mac.scope.open("b");
    await _until(() => mac.current is SyncLive && relay._log.length > before);
    final other = await _device("Other", State.initial("else"));
    await other.linkWithCode((await mac.offer()).code);
    await _until(
      () => ["a", "b"].every((id) => other.scope.read(world).tab(id) != null),
    );
  });

  test("a stream that nobody reads any more does not keep the device from "
      "syncing", () async {
    final relay = _Relay();
    final address = await relay.serve();
    final mac = await _device("Mac", long);
    await mac.begin(address);
    await _until(() => mac.current is SyncLive);
    final code = (await mac.offer()).code;

    var calls = 0;
    ClientChannel withOneUnread(Uri server) {
      final channel = Remote.dialled(server);
      if (calls++ == 0) {
        SyncClient(channel)
            .watch(
              WatchRequest(),
              options: CallOptions(
                metadata: {"authorization": relay._groups.keys.first},
              ),
            )
            .listen((_) {})
            .pause();
      }
      return channel;
    }

    final other = await _device(
      "Other",
      State.initial("else"),
      dial: withOneUnread,
      patience: const Duration(seconds: 1),
    );
    final failed = other.status.firstWhere((status) => status is SyncFailed);
    await other.linkWithCode(code);
    expect("${await failed}", contains("Deadline"));
    await _until(() => other.current is SyncLive);
    expect(calls, 2);
    expect(_visits(other), many);
  });

  Future<(Syncer, Syncer)> three(_Relay relay) async {
    final address = await relay.serve();
    final mac = await _device("Mac", State.initial(home));
    await mac.begin(address);
    await _until(() => mac.current is SyncLive);
    final others = [
      for (final name in ["Other", "Leaving"])
        await _device(name, State.initial("$name-home")),
    ];
    for (final other in others) {
      await other.linkWithCode((await mac.offer()).code);
      await _until(() => other.current is SyncLive);
    }
    return (mac, others.first);
  }

  Future<void> unlinking(Syncer mac) async {
    Peer? leaving() => switch (mac.current) {
      SyncLive(:final peers) =>
        peers.where((peer) => peer.name == "Leaving").firstOrNull,
      _ => null,
    };
    await _until(() => leaving() != null);
    await mac.unlink(leaving()!.id);
  }

  test("a device follows the group to its new key though the line breaks on "
      "the way there", () async {
    final relay = _Relay();
    final (mac, other) = await three(relay);
    relay.noticesLost = 4;
    await unlinking(mac);
    await _until(() => relay.noticesLost == 0 && other.current is SyncLive);
    await mac.scope.open("later");
    await _until(() => other.scope.read(world).tab("later") != null);
  });

  test(
    "what comes from a device right while another is unlinked is not lost",
    () async {
      final relay = _Relay();
      final (mac, other) = await three(relay);
      await _until(() => (mac.current as SyncLive).peers.length == 3);
      relay.moves = () async {
        relay.deaf = (mac.current as SyncLive).peers
            .firstWhere((peer) => peer.me)
            .id;
        final before = relay._log.length;
        await other.scope.open("just-now");
        await _until(() => relay._log.length > before);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      };
      await unlinking(mac);
      await _until(() => mac.current is SyncLive && other.current is SyncLive);
      await mac.scope.open("later");
      await _until(() => other.scope.read(world).tab("later") != null);
      for (final one in [mac, other]) {
        expect(one.scope.read(world).tab("just-now"), isNotNull);
      }
    },
  );
}
