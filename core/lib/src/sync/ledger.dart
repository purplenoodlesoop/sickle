import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "ledger.freezed.dart";
part "ledger.g.dart";

@freezed
abstract class Change with _$Change {
  const factory Change({
    required String id,
    required String key,
    required int base,
    Object? value,
  }) = _Change;

  factory Change.fromJson(Map<String, Object?> json) => _$ChangeFromJson(json);
}

@freezed
sealed class Mark with _$Mark {
  const factory Mark.present(Object? value) = Present;
  const factory Mark.gone(int at) = Gone;

  factory Mark.fromJson(Map<String, Object?> json) => _$MarkFromJson(json);
}

@freezed
abstract class Ledger with _$Ledger {
  const Ledger._();

  const factory Ledger({
    @Default(IMapConst({})) IMap<String, Mark> entries,
    @Default(0) int seq,
  }) = _Ledger;

  factory Ledger.fromJson(Map<String, Object?> json) => _$LedgerFromJson(json);

  static const empty = Ledger();

  Ledger applying(Change change, int at) {
    final value = change.value;
    final current = entries[change.key];
    if (value == null) {
      return copyWith(entries: entries.add(change.key, Mark.gone(at)), seq: at);
    }
    if (current is Gone && change.base < current.at) {
      return copyWith(seq: at);
    }
    return copyWith(
      entries: entries.add(change.key, Mark.present(value)),
      seq: at,
    );
  }

  /// The ledger after [pending] lands in order after [seq]. A long run is
  /// applied to one mutable copy, since adding to an [IMap] one entry at a time
  /// slows down as the map grows.
  Ledger replaying(Iterable<Change> pending) {
    final changes = pending.toList();
    if (changes.length <= _foldLimit) {
      return changes.indexed.fold(
        this,
        (ledger, step) => ledger.applying(step.$2, seq + step.$1 + 1),
      );
    }
    final marks = entries.unlock;
    var at = seq;
    for (final change in changes) {
      at += 1;
      final value = change.value;
      final current = marks[change.key];
      if (value == null) {
        marks[change.key] = Mark.gone(at);
      } else if (current is! Gone || change.base >= current.at) {
        marks[change.key] = Mark.present(value);
      }
    }
    return Ledger(entries: marks.lock, seq: at);
  }

  static const _foldLimit = 32;

  IMap<String, Object?> get values => IMap.fromEntries(
    entries.entries
        .where((entry) => entry.value is Present)
        .map((entry) => MapEntry(entry.key, (entry.value as Present).value)),
  );
}
