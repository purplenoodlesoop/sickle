import "dart:async";
import "dart:typed_data";

import "package:fixnum/fixnum.dart";
import "package:grpc/grpc.dart";
import "package:sickle_core/gen/sickle/sync/v1/sync.pbgrpc.dart" as wire;
import "package:sickle_core/src/sync/link.dart";

final class Remote implements LinkRelay {
  Remote._(this.server, this._channel, {this.group, this.device})
    : _client = wire.SyncClient(_channel);

  factory Remote(Uri server, {String? group, String? device}) => Remote._(
    server,
    ClientChannel(
      server.host,
      port: server.hasPort ? server.port : (server.scheme == "http" ? 80 : 443),
      options: ChannelOptions(
        credentials: server.scheme == "http"
            ? const ChannelCredentials.insecure()
            : const ChannelCredentials.secure(),
        keepAlive: const ClientKeepAliveOptions(
          pingInterval: Duration(seconds: 30),
        ),
      ),
    ),
    group: group,
    device: device,
  );

  final Uri server;
  final String? group;
  final String? device;
  final ClientChannel _channel;
  final wire.SyncClient _client;

  static const _deadline = Duration(seconds: 20);

  Remote withGroup(String group) =>
      Remote._(server, _channel, group: group, device: device);

  CallOptions _options({bool long = false}) => CallOptions(
    metadata: {
      if (group case final group?) "authorization": "Bearer $group",
      "sickle-device": ?device,
    },
    timeout: long ? null : _deadline,
  );

  Future<void> join(String id, List<int> publicKey, List<int> sealedName) =>
      _client.join(
        wire.JoinRequest(
          device: wire.Device(
            id: id,
            publicKey: publicKey,
            sealedName: sealedName,
          ),
        ),
        options: _options(),
      );

  Future<List<wire.Device>> devices() async => (await _client.devices(
    wire.DevicesRequest(),
    options: _options(),
  )).devices;

  Future<void> leave(String id) =>
      _client.leave(wire.LeaveRequest(deviceId: id), options: _options());

  Future<void> move(Map<String, List<int>> notices) => _client.move(
    wire.MoveRequest(
      notices: [
        for (final MapEntry(:key, :value) in notices.entries)
          wire.Sealed(deviceId: key, sealedKey: value),
      ],
    ),
    options: _options(),
  );

  Future<Uint8List?> notice(String id) async {
    try {
      final found = await _client.notice(
        wire.NoticeRequest(deviceId: id),
        options: _options(),
      );
      return Uint8List.fromList(found.sealedKey);
    } on GrpcError catch (error) {
      if (error.code == StatusCode.notFound) {
        return null;
      }
      rethrow;
    }
  }

  Future<int> push(List<(String, List<int>)> drafts) async =>
      (await _client.push(
        wire.PushRequest(
          drafts: [
            for (final (id, sealed) in drafts)
              wire.Draft(id: id, sealed: sealed),
          ],
        ),
        options: _options(),
      )).head.toInt();

  Future<wire.PullResponse> pull(int after) => _client.pull(
    wire.PullRequest(after: Int64(after), limit: 500),
    options: _options(),
  );

  Stream<wire.WatchResponse> watch(int after) => _client
      .watch(
        wire.WatchRequest(after: Int64(after)),
        options: _options(long: true),
      )
      .flowing;

  Future<void> compact(int seq, List<int> sealed) => _client.compact(
    wire.CompactRequest(
      snapshot: wire.Snapshot(seq: Int64(seq), sealed: sealed),
    ),
    options: _options(),
  );

  Future<({String slot, DateTime expires})> open() async {
    final opened = await _client.open(wire.OpenRequest(), options: _options());
    return (
      slot: opened.slot,
      expires: DateTime.fromMillisecondsSinceEpoch(opened.expiresMs.toInt()),
    );
  }

  @override
  Future<List<String>> slots() async =>
      (await _client.slots(wire.SlotsRequest(), options: _options())).slots;

  @override
  Future<String> knock(String slot) async {
    try {
      return (await _client.knock(
        wire.KnockRequest(slot: slot),
        options: _options(),
      )).attempt;
    } on GrpcError catch (error) {
      throw LinkFailed(switch (error.code) {
        StatusCode.resourceExhausted => LinkFailure.exhausted,
        StatusCode.notFound => LinkFailure.expired,
        _ => LinkFailure.wrongCode,
      });
    }
  }

  @override
  Future<void> send(
    String slot,
    String attempt,
    LinkRole role,
    List<int> payload,
  ) => _client.send(
    wire.SendRequest(
      slot: slot,
      attempt: attempt,
      role: role.onWire,
      payload: payload,
    ),
    options: _options(),
  );

  @override
  Future<List<Uint8List>> receive(
    String slot,
    String attempt,
    LinkRole role,
    int after,
  ) async {
    try {
      final heard = await _client.receive(
        wire.ReceiveRequest(
          slot: slot,
          attempt: attempt,
          role: role.onWire,
          after: after,
        ),
        options: _options(),
      );
      return [
        for (final payload in heard.payloads) Uint8List.fromList(payload),
      ];
    } on GrpcError catch (error) {
      if (error.code == StatusCode.notFound &&
          error.message == "no such attempt") {
        return const [];
      }
      if (error.code == StatusCode.notFound) {
        throw const LinkFailed(LinkFailure.expired);
      }
      rethrow;
    }
  }

  Future<void> close() => _channel.shutdown();
}

extension Flowing<T> on Stream<T> {
  /// The same events, taken from the source as they come, however long the
  /// listener is busy with one. A gRPC stream that waits for its listener fills
  /// the window of the whole connection, and then the listener gets no answer
  /// to its own calls over it.
  Stream<T> get flowing {
    final events = StreamController<T>();
    late final StreamSubscription<T> source;
    events
      ..onListen = () {
        source = listen(
          events.add,
          onError: events.addError,
          onDone: events.close,
        );
      }
      ..onCancel = () => source.cancel();
    return events.stream;
  }
}

extension on LinkRole {
  wire.Role get onWire => switch (this) {
    LinkRole.opener => wire.Role.ROLE_OPENER,
    LinkRole.joiner => wire.Role.ROLE_JOINER,
  };
}
