import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/json/swift_date.dart";
import "package:sickle_core/src/tab/tab.dart";

part "records.freezed.dart";
part "records.g.dart";

@freezed
abstract class ArchivedTab with _$ArchivedTab {
  const factory ArchivedTab({
    required Tab tab,
    required String space,
    @SwiftDate() required DateTime archivedAt,
  }) = _ArchivedTab;

  factory ArchivedTab.fromJson(Map<String, Object?> json) =>
      _$ArchivedTabFromJson(json);
}

@freezed
abstract class HistoryEntry with _$HistoryEntry {
  const factory HistoryEntry({
    required String url,
    required String title,
    @SwiftDate() required DateTime visitedAt,
    required int visits,
  }) = _HistoryEntry;

  factory HistoryEntry.fromJson(Map<String, Object?> json) =>
      _$HistoryEntryFromJson(json);
}

@freezed
abstract class Session with _$Session {
  const factory Session({
    @Default(IListConst([])) IList<String> openSpaces,
    String? activeSpace,
  }) = _Session;

  factory Session.fromJson(Map<String, Object?> json) =>
      _$SessionFromJson(json);

  static const empty = Session();
}

@freezed
abstract class KeyCombo with _$KeyCombo {
  const factory KeyCombo({
    required String key,
    @Default(false) bool command,
    @Default(false) bool option,
    @Default(false) bool shift,
    @Default(false) bool control,
  }) = _KeyCombo;

  factory KeyCombo.fromJson(Map<String, Object?> json) =>
      _$KeyComboFromJson(json);
}

extension History on IList<HistoryEntry> {
  IList<HistoryEntry> visiting(
    String url, {
    required String title,
    required DateTime at,
    required int limit,
  }) {
    final index = indexWhere((entry) => entry.url == url);
    final next = index < 0
        ? add(HistoryEntry(url: url, title: title, visitedAt: at, visits: 1))
        : removeAt(index).add(
            HistoryEntry(
              url: url,
              title: title.isEmpty ? this[index].title : title,
              visitedAt: at,
              visits: this[index].visits + 1,
            ),
          );
    return next.length > limit ? next.sublist(next.length - limit) : next;
  }
}
