import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/search/command_catalog.dart";
import "package:sickle_core/src/search/search_index.dart";
import "package:sickle_core/src/search/typed_url.dart";

part "search_entries.freezed.dart";

@freezed
abstract class Entry with _$Entry {
  const Entry._();

  const factory Entry({
    required SearchHit hit,
    required String title,
    required String url,
    required int recency,
  }) = _Entry;

  factory Entry.of(SearchHit hit, String title, String url, int recency) =>
      Entry(
        hit: hit,
        title: title.toLowerCase(),
        url: url.toLowerCase(),
        recency: recency,
      );

  int score(String query) {
    if (title.startsWith(query)) {
      return 4;
    }
    if (title.contains(" $query")) {
      return 3;
    }
    if (url.contains("://$query") || url.contains(".$query")) {
      return 3;
    }
    if (title.contains(query)) {
      return 2;
    }
    if (url.contains(query)) {
      return 1;
    }
    return 0;
  }
}

@freezed
abstract class SearchEntries with _$SearchEntries {
  const SearchEntries._();

  const factory SearchEntries({
    required IList<Entry> tabs,
    required IList<Entry> spaces,
    required IList<Entry> archive,
    required IList<Entry> history,
  }) = _SearchEntries;

  factory SearchEntries.of(SearchIndex index) => SearchEntries(
    tabs: index.tabs.indexed
        .map(
          (e) => Entry.of(
            SearchHit(
              id: "tab:${e.$2.id}",
              kind: HitKind.tab,
              title: e.$2.title,
              subtitle: e.$2.host,
            ),
            e.$2.title,
            e.$2.url,
            -e.$1,
          ),
        )
        .toIList(),
    spaces: index.spaces.indexed
        .map(
          (e) => Entry.of(
            SearchHit(
              id: "space:${e.$2.id}",
              kind: HitKind.space,
              title: e.$2.name,
              subtitle: "Space",
            ),
            e.$2.name,
            "",
            -e.$1,
          ),
        )
        .toIList(),
    archive: index.archive.indexed
        .map(
          (e) => Entry.of(
            SearchHit(
              id: "archived:${e.$2.id}",
              kind: HitKind.archived,
              title: e.$2.title,
              subtitle: "Archived",
            ),
            e.$2.title,
            e.$2.url,
            -e.$1,
          ),
        )
        .toIList(),
    history: index.history.indexed
        .map(
          (e) => Entry.of(
            SearchHit(
              id: "url:${e.$2.url}",
              kind: HitKind.history,
              title: e.$2.title.isEmpty ? e.$2.url : e.$2.title,
              subtitle: Uri.tryParse(e.$2.url)?.host,
            ),
            e.$2.title,
            e.$2.url,
            -e.$1,
          ),
        )
        .toIList(),
  );

  static const _recentShown = 8;

  IList<SearchHit> results(
    String query, {
    CommandCatalog catalog = const CommandCatalog(),
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return recent;
    }
    final lower = trimmed.toLowerCase();
    return [
      if (trimmed.guessedUrl case final String url)
        SearchHit(id: "url:$url", kind: HitKind.url, title: url),
      SearchHit(
        id: "search:$trimmed",
        kind: HitKind.search,
        title: trimmed,
        subtitle: "Google",
      ),
      ...tabs.ranked(lower, 6),
      ...spaces.ranked(lower, 3),
      ...catalog.matching(trimmed).take(4),
      ...archive.ranked(lower, 4),
      ...history.ranked(lower, 6),
    ].toIList();
  }

  IList<SearchHit> get recent =>
      history.take(_recentShown).map((e) => e.hit).toIList();
}

extension RankedEntries on IList<Entry> {
  Iterable<SearchHit> ranked(String query, int shown) {
    final scored =
        [
          for (final entry in this)
            if (entry.score(query) case final score when score > 0)
              (score, entry),
        ]..sort((a, b) {
          final byScore = b.$1.compareTo(a.$1);
          return byScore != 0 ? byScore : b.$2.recency.compareTo(a.$2.recency);
        });
    return scored.take(shown).map((s) => s.$2.hit);
  }
}
