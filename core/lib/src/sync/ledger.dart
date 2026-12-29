import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "ledger.freezed.dart";
part "ledger.g.dart";

@freezed
abstract class Change with _$Change {
  const Change._();

  const factory Change({
    required String id,
    required String key,
    required int base,
    Object? value,
  }) = _Change;

  factory Change.fromJson(Map<String, Object?> json) => _$ChangeFromJson(json);

  static const _unnumbered = 0;

  bool get deletes => value == null;

  /// The mark that this leaves on [mark] before the relay has numbered it.
  Mark over(Mark? mark) => switch (mark) {
    Gone() when deletes => mark,
    Gone(:final at) when base < at => mark,
    _ when deletes => const Mark.gone(_unnumbered),
    _ => Mark.present(value),
  };

  Change knowing(int at) => base < at ? copyWith(base: at) : this;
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

  /// The marks after what this device has yet to hear back is laid over them.
  /// What it deleted itself it may always bring back; only a deletion that came
  /// from the relay, and that the change did not know of, keeps a key away.
  Ledger awaiting(Iterable<Change> pending) {
    final marks = <String, Mark>{};
    for (final change in pending) {
      marks[change.key] = change.over(marks[change.key] ?? entries[change.key]);
    }
    return copyWith(
      entries: marks.length <= _fewMarks
          ? entries.addAll(marks.lock)
          : (entries.unlock..addAll(marks)).lock,
    );
  }

  static const _fewMarks = 32;

  /// The number that a change made now says it knows of. A group that moved on
  /// to another key counts from the start again, but keeps its deletions.
  int baseOf(String key) => switch (entries[key]) {
    Gone(:final at) when at > seq => at,
    _ => seq,
  };

  IMap<String, Object?> get values => IMap.fromEntries(
    entries.entries
        .where((entry) => entry.value is Present)
        .map((entry) => MapEntry(entry.key, (entry.value as Present).value)),
  );
}
