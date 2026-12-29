import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/sync/ledger.dart";
import "package:sickle_core/src/sync/projection.dart";

part "engine.freezed.dart";
part "engine.g.dart";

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

  /// The confirmed ledger with every pending change replayed on it, and the
  /// values that leaves, each worked out once per replica. Recording carries
  /// both forward a change at a time, so a device with a long history does not
  /// replay and re-read all of it on every edit.
  static final _tips = Expando<Ledger>("tip");
  static final _views = Expando<Values>("view");

  Ledger get _tip => _tips[this] ??= confirmed.replaying(pending);

  Values get view => _views[this] ??= _tip.values;

  IList<Change> get unsent => pending.skip(sent).toIList();

  (Replica, IList<Change>) recording(Values now, String Function() newId) {
    final before = view;
    final changes = [
      for (final key in {...before.keys, ...now.keys})
        if (!now.containsKey(key))
          Change(id: newId(), key: key, base: confirmed.seq)
        else if (!_deep(before[key], now[key]))
          Change(id: newId(), key: key, base: confirmed.seq, value: now[key]),
    ].lock;
    if (changes.isEmpty) {
      return (this, changes);
    }
    final next = copyWith(pending: pending.addAll(changes));
    final tip = _tip.replaying(changes);
    var values = before;
    for (final change in changes) {
      values = switch (tip.entries[change.key]) {
        Present(:final value) => values.add(change.key, value),
        _ => values.remove(change.key),
      };
    }
    _tips[next] = tip;
    _views[next] = values;
    return (next, changes);
  }

  Replica sending(int count) => copyWith(sent: sent + count);

  Replica receiving(Iterable<(int, Change)> sequenced) {
    var ledger = confirmed;
    var waiting = pending;
    var delivered = sent;
    for (final (at, change) in sequenced) {
      if (at <= ledger.seq) {
        continue;
      }
      ledger = ledger.applying(change, at);
      final index = waiting.indexWhere((mine) => mine.id == change.id);
      if (index >= 0) {
        waiting = waiting.removeAt(index);
        if (index < delivered) {
          delivered -= 1;
        }
      }
    }
    return copyWith(confirmed: ledger, pending: waiting, sent: delivered);
  }

  Replica restarting(Ledger snapshot) =>
      Replica(confirmed: snapshot, pending: pending);

  Replica get resending => copyWith(sent: 0);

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
