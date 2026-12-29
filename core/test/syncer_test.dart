import "dart:async";
import "dart:io";

import "package:fixnum/fixnum.dart";
import "package:grpc/grpc.dart";
import "package:sickle_core/gen/sickle/sync/v1/sync.pbgrpc.dart";
import "package:sickle_core/sickle_core.dart" hide Change;
import "package:test/test.dart";

import "support.dart";

/// A relay with one group, whose line breaks when it is told to.
class _Relay extends SyncServiceBase {
  final _log = <Change>[];
  final _watching = <StreamController<WatchResponse>>[];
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
      _take(request.drafts);
    }
    if (ends != null) {
      breaks = null;
      throw const GrpcError.unavailable("the line broke");
    }
    return PushResponse(head: Int64(_log.length));
  }

  void _take(List<Draft> drafts) {
    pages.add(drafts.length);
    final known = {for (final change in _log) change.id};
    final fresh = [
      for (final draft in drafts)
        if (!known.contains(draft.id)) draft,
    ];
    final numbered = [
      for (final (index, draft) in fresh.indexed)
        Change(
          seq: Int64(_log.length + index + 1),
          id: draft.id,
          sealed: draft.sealed,
        ),
    ];
    _log.addAll(numbered);
    for (final device in _watching) {
      device.add(WatchResponse(changes: numbered));
    }
  }

  @override
  Stream<WatchResponse> watch(ServiceCall call, WatchRequest request) {
    final device = StreamController<WatchResponse>()
      ..add(WatchResponse(changes: _log.skip(request.after.toInt())));
    _watching.add(device);
    return device.stream;
  }

  @override
  Future<PullResponse> pull(ServiceCall call, PullRequest request) async =>
      PullResponse(
        changes: _log.skip(request.after.toInt()).take(request.limit),
        head: Int64(_log.length),
      );

  @override
  Future<JoinResponse> join(ServiceCall call, JoinRequest request) async =>
      JoinResponse();

  @override
  Future<DevicesResponse> devices(
    ServiceCall call,
    DevicesRequest request,
  ) async => DevicesResponse();

  @override
  Future<OpenResponse> open(ServiceCall call, OpenRequest request) async =>
      OpenResponse(slot: "slot");

  @override
  Future<CompactResponse> compact(
    ServiceCall call,
    CompactRequest request,
  ) async => throw const GrpcError.invalidArgument("it keeps every change");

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
        SyncClient(channel).watch(WatchRequest()).listen((_) {}).pause();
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
}
