import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/state/state.dart";

part "search_index.freezed.dart";

enum HitKind { url, search, suggestion, tab, archived, history, space, action }

@freezed
abstract class SearchHit with _$SearchHit {
  const factory SearchHit({
    required String id,
    required HitKind kind,
    required String title,
    String? subtitle,
  }) = _SearchHit;
}

@freezed
abstract class IndexedPage with _$IndexedPage {
  const factory IndexedPage({
    required String id,
    required String title,
    required String url,
    String? host,
  }) = _IndexedPage;
}

@freezed
abstract class IndexedSpace with _$IndexedSpace {
  const factory IndexedSpace({required String id, required String name}) =
      _IndexedSpace;
}

@freezed
abstract class IndexedVisit with _$IndexedVisit {
  const factory IndexedVisit({required String url, required String title}) =
      _IndexedVisit;
}

@freezed
abstract class SearchIndex with _$SearchIndex {
  const factory SearchIndex({
    @Default(false) bool isPrivate,
    @Default(IListConst([])) IList<IndexedPage> tabs,
    @Default(IListConst([])) IList<IndexedSpace> spaces,
    @Default(IListConst([])) IList<IndexedPage> archive,
    @Default(IListConst([])) IList<IndexedVisit> history,
  }) = _SearchIndex;
}

extension Searching on State {
  static const historyShipped = 5000;

  SearchIndex searchIndex(String spaceId) {
    final own = space(spaceId);
    final isPrivate = own?.isPrivate ?? false;
    final ownTabs = own?.tabs ?? const IListConst([]);
    final tabs = isPrivate
        ? ownTabs
        : favorites
              .addAll(ownTabs)
              .addAll(
                liveSpaces.where((s) => s.id != spaceId).expand((s) => s.tabs),
              );
    return SearchIndex(
      isPrivate: isPrivate,
      tabs: tabs
          .map(
            (t) => IndexedPage(
              id: t.id,
              title: t.displayTitle,
              url: t.url,
              host: t.host,
            ),
          )
          .toIList(),
      spaces: isPrivate
          ? const IListConst([])
          : liveSpaces
                .map((s) => IndexedSpace(id: s.id, name: s.name))
                .toIList(),
      archive: isPrivate
          ? const IListConst([])
          : archive.reversed
                .map(
                  (a) => IndexedPage(
                    id: a.tab.id,
                    title: a.tab.displayTitle,
                    url: a.tab.url,
                  ),
                )
                .toIList(),
      history: isPrivate
          ? const IListConst([])
          : history
                .sublist(
                  (history.length - historyShipped).clamp(0, history.length),
                )
                .reversed
                .map((h) => IndexedVisit(url: h.url, title: h.title))
                .toIList(),
    );
  }
}
