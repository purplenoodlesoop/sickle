import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/sync/ledger.dart";
import "package:sickle_core/src/sync/projection.dart";

part "engine.freezed.dart";
part "engine.g.dart";

/// What the relay has confirmed, and the changes of this device that it has not
/// confirmed yet, the first [sent] of which it may have.
///
/// Of the others there is one for each key at most, the latest: it alone
/// decides what the key comes to. That holds because a change that brings back
/// what this device deleted itself waits until that deletion has its number,
/// and then says that it knows of it. A deletion by another device that it did
/// not know of still wins over it, on every device alike.
@freezed
abstract class Replica with _$Replica {
  const Replica._();

  const factory Replica({
    @Default(Ledger.empty) Ledger confirmed,
    @Default(IListConst([])) IList<Change> pending,
    @Default(0) int sent,
  }) = _Replica;

  factory Replica.fromJson(Map<String, Object?> json) =>
      _$ReplicaFromJson(json);

  static const empty = Replica();

  /// The confirmed marks with every pending change laid over them, and the
  /// values that leaves, each worked out once per replica. Recording carries
  /// both forward a change at a time, so a device with a long history does not
  /// re-read all of it on every edit.
  static final _tips = Expando<Ledger>("tip");
  static final _views = Expando<Values>("view");

  Ledger get _tip => _tips[this] ??= confirmed.awaiting(pending);

  Values get view => _views[this] ??= _tip.values;

  Iterable<Change> get _flying => pending.take(sent);

  /// What can be sent now, in its order.
  IList<Change> get unsent {
    final deleted = {
      for (final change in _flying)
        if (change.deletes) change.key,
    };
    return pending
        .skip(sent)
        .where((change) => change.deletes || !deleted.contains(change.key))
        .toIList();
  }

  (Replica, IList<Change>) recording(Values now, String Function() newId) {
    final before = view;
    Change change(String key, [Object? value]) => Change(
      id: newId(),
      key: key,
      base: confirmed.baseOf(key),
      value: value,
    );
    final changes = [
      for (final key in {...before.keys, ...now.keys})
        if (!now.containsKey(key))
          change(key)
        else if (!_deep(before[key], now[key]))
          change(key, now[key]),
    ].lock;
    if (changes.isEmpty) {
      return (this, changes);
    }
    final changed = {for (final change in changes) change.key};
    final next = copyWith(
      pending: [
        ..._flying,
        for (final waiting in pending.skip(sent))
          if (!changed.contains(waiting.key)) waiting,
        ...changes,
      ].lock,
    );
    final tip = _tip.awaiting(changes);
    _tips[next] = tip;
    _views[next] = changes.fold<Values>(
      before,
      (values, change) => switch (tip.entries[change.key]) {
        Present(:final value) => values.add(change.key, value),
        _ => values.remove(change.key),
      },
    );
    return (next, changes);
  }

  /// With [changes], some of the unsent, on their way.
  Replica sending(Iterable<Change> changes) {
    final ids = {for (final change in changes) change.id};
    final waiting = pending.skip(sent);
    return copyWith(
      pending: [
        ..._flying,
        ...waiting.where((change) => ids.contains(change.id)),
        ...waiting.where((change) => !ids.contains(change.id)),
      ].lock,
      sent: sent + ids.length,
    );
  }

  Replica receiving(Iterable<(int, Change)> sequenced) {
    var ledger = confirmed;
    var waiting = pending;
    var delivered = sent;
    for (final (at, change) in sequenced) {
      if (at <= ledger.seq) {
        continue;
      }
      final before = ledger.entries[change.key];
      ledger = ledger.applying(change, at);
      final index = waiting.indexWhere((mine) => mine.id == change.id);
      if (index >= 0) {
        waiting = waiting.removeAt(index);
        if (index < delivered) {
          delivered -= 1;
        }
        if (change.deletes) {
          waiting = _numbered(waiting, change.key, at, over: before);
        }
      }
    }
    return copyWith(confirmed: ledger, pending: waiting, sent: delivered);
  }

  /// What brings [key] back knows now that this device's own deletion of it has
  /// the number [at], unless another device had deleted it before that.
  static IList<Change> _numbered(
    IList<Change> waiting,
    String key,
    int at, {
    required Mark? over,
  }) => waiting
      .map(
        (change) =>
            change.key != key ||
                change.deletes ||
                (over is Gone && change.base < over.at)
            ? change
            : change.knowing(at),
      )
      .toIList();

  /// The group's [snapshot] in place of what was confirmed. It may hold changes
  /// that were on their way, with no word of their own that they arrived.
  Replica restarting(Ledger snapshot) {
    final latest = {for (final change in _flying) change.key: change};
    final arrived = {
      for (final MapEntry(:key, value: change) in latest.entries)
        if (switch (snapshot.entries[key]) {
          Gone() => change.deletes,
          Present(:final value) => _deep(value, change.value),
          null => false,
        })
          key,
    };
    final flying = _flying.where((change) => !arrived.contains(change.key));
    return Replica(
      confirmed: snapshot,
      pending: [
        ...flying,
        for (final change in pending.skip(sent))
          switch (snapshot.entries[change.key]) {
            Gone(:final at) when arrived.contains(change.key) => change.knowing(
              at,
            ),
            _ => change,
          },
      ].lock,
      sent: flying.length,
    );
  }

  /// Once everything that the relay has is here, nothing is on its way: what is
  /// still pending never arrived, and only the latest for each key matters.
  Replica get settled => (sent == 0 ? this : copyWith(sent: 0)).tidy;

  /// An earlier Sickle kept every change that it had not sent.
  Replica get tidy {
    final waiting = pending.skip(sent);
    final latest = {for (final change in waiting) change.key: change.id};
    return latest.length == waiting.length
        ? this
        : copyWith(
            pending: [
              ..._flying,
              for (final change in waiting)
                if (latest[change.key] == change.id) change,
            ].lock,
          );
  }

  /// What a new group begins with. It keeps this device's own deletions from
  /// what another one changes that has yet to hear of them.
  Ledger get carried => Ledger(
    entries: _tip.entries.map(
      (key, mark) => MapEntry(key, switch (mark) {
        Gone(at: 0) => Mark.gone(confirmed.seq + pending.length),
        _ => mark,
      }),
    ),
  );

  /// Goes on in a group with another key, whose snapshot is yet to come. Until
  /// then this holds what was known, so that only what changes here is recorded
  /// and not all there is, which would undo what the others did meanwhile. The
  /// numbers begin anew, and the deletions keep theirs.
  Replica get following {
    final before = confirmed.copyWith(seq: 0);
    return Replica(
      confirmed: before,
      pending: pending
          .map(
            (change) => switch (confirmed.entries[change.key]) {
              Gone(:final at) when change.base < at => change,
              _ => change.copyWith(base: before.baseOf(change.key)),
            },
          )
          .toIList(),
      sent: sent,
    );
  }

  static bool _deep(Object? a, Object? b) =>
      identical(a, b) ||
      switch ((a, b)) {
        (final Map<Object?, Object?> x, final Map<Object?, Object?> y) =>
          x.length == y.length &&
              x.keys.every((k) => y.containsKey(k) && _deep(x[k], y[k])),
        (final List<Object?> x, final List<Object?> y) =>
          x.length == y.length &&
              [
                for (var i = 0; i < x.length; i++) i,
              ].every((i) => _deep(x[i], y[i])),
        _ => a == b,
      };
}
