import "dart:async";
import "dart:convert";
import "dart:math";
import "dart:typed_data";

import "package:sickle_core/src/sync/seal.dart";
import "package:sickle_core/src/sync/spake2.dart";

enum LinkRole { opener, joiner }

enum LinkFailure { noCode, wrongCode, expired, exhausted }

final class LinkFailed implements Exception {
  const LinkFailed(this.reason);

  final LinkFailure reason;

  @override
  String toString() => "LinkFailed($reason)";
}

abstract interface class LinkRelay {
  Future<List<String>> slots();

  Future<String> knock(String slot);

  Future<void> send(
    String slot,
    String attempt,
    LinkRole role,
    List<int> payload,
  );

  Future<List<Uint8List>> receive(
    String slot,
    String attempt,
    LinkRole role,
    int after,
  );
}

final class Linking {
  Linking(
    this.relay, {
    this.poll = const Duration(milliseconds: 700),
    this.patience = const Duration(seconds: 8),
  });

  final LinkRelay relay;
  final Duration poll;
  final Duration patience;

  static const attempts = ["1", "2", "3"];
  static final _joiner = utf8.encode("sickle joiner");
  static final _opener = utf8.encode("sickle opener");

  static String newPin() {
    final random = Random.secure();
    return List<int>.generate(4, (_) => random.nextInt(10)).join();
  }

  Future<void> offer({
    required String slot,
    required String pin,
    required GroupKey key,
    required DateTime until,
  }) async {
    final w = Spake2.passwordScalar(pin, utf8.encode(slot));
    final waiting = <String, Spake2Keys>{};
    final failed = <String>{};
    while (DateTime.now().isBefore(until)) {
      for (final attempt in attempts.where((a) => !failed.contains(a))) {
        final keys = waiting[attempt];
        if (keys == null) {
          final heard = await relay.receive(slot, attempt, LinkRole.opener, 0);
          if (heard.isEmpty) {
            continue;
          }
          final side = Spake2.second(w: w, idA: _joiner, idB: _opener);
          final Spake2Keys finished;
          try {
            finished = side.finish(heard.first, aad: _aad(slot, attempt));
          } on FormatException {
            failed.add(attempt);
            continue;
          }
          waiting[attempt] = finished;
          await relay.send(slot, attempt, LinkRole.opener, [
            ...side.message,
            ...finished.mine,
          ]);
          continue;
        }
        final heard = await relay.receive(slot, attempt, LinkRole.opener, 1);
        if (heard.isEmpty) {
          continue;
        }
        if (!keys.confirms(heard.first)) {
          failed.add(attempt);
          continue;
        }
        final sealed = await Box(
          keys.shared.derive("sickle link"),
        ).seal(key.bytes, _aad(slot, attempt));
        await relay.send(slot, attempt, LinkRole.opener, sealed);
        return;
      }
      if (failed.length == attempts.length) {
        throw const LinkFailed(LinkFailure.exhausted);
      }
      await Future<void>.delayed(poll);
    }
    throw const LinkFailed(LinkFailure.expired);
  }

  Future<GroupKey> join(String pin) async {
    final open = await relay.slots();
    if (open.isEmpty) {
      throw const LinkFailed(LinkFailure.noCode);
    }
    for (final slot in open.reversed) {
      try {
        return await _joining(slot, pin);
      } on LinkFailed {
        continue;
      }
    }
    throw const LinkFailed(LinkFailure.wrongCode);
  }

  Future<GroupKey> _joining(String slot, String pin) async {
    final attempt = await relay.knock(slot);
    final side = Spake2.first(
      w: Spake2.passwordScalar(pin, utf8.encode(slot)),
      idA: _joiner,
      idB: _opener,
    );
    await relay.send(slot, attempt, LinkRole.joiner, side.message);
    final reply = await _awaiting(slot, attempt, 0);
    if (reply == null || reply.length != 65 + 32) {
      throw const LinkFailed(LinkFailure.wrongCode);
    }
    final Spake2Keys keys;
    try {
      keys = side.finish(reply.sublist(0, 65), aad: _aad(slot, attempt));
    } on FormatException {
      throw const LinkFailed(LinkFailure.wrongCode);
    }
    await relay.send(slot, attempt, LinkRole.joiner, keys.mine);
    if (!keys.confirms(reply.sublist(65))) {
      throw const LinkFailed(LinkFailure.wrongCode);
    }
    final sealed = await _awaiting(slot, attempt, 1);
    if (sealed == null) {
      throw const LinkFailed(LinkFailure.expired);
    }
    return GroupKey(
      await Box(
        keys.shared.derive("sickle link"),
      ).open(sealed, _aad(slot, attempt)),
    );
  }

  Future<Uint8List?> _awaiting(String slot, String attempt, int after) async {
    final until = DateTime.now().add(patience);
    while (DateTime.now().isBefore(until)) {
      final heard = await relay.receive(slot, attempt, LinkRole.joiner, after);
      if (heard.isNotEmpty) {
        return heard.first;
      }
      await Future<void>.delayed(poll);
    }
    return null;
  }

  static List<int> _aad(String slot, String attempt) =>
      utf8.encode("$slot/$attempt");
}
