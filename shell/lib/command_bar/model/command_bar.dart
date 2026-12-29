import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/command_bar/model/core_search.dart";
import "package:sickle_core/sickle_core.dart"
    show $SearchEntriesCopyWith, SearchEntries;

part "command_bar.freezed.dart";

@freezed
abstract class CommandBar with _$CommandBar {
  const CommandBar._();

  const factory CommandBar({
    required bool open,
    required String query,
    @Default(IListConst([])) IList<CommandResult> results,
    @Default(0) int selected,
    @Default(0) int generation,
    @Default(false) bool fresh,
    @Default(false) bool standalone,
    SearchEntries? index,
  }) = _CommandBar;

  static const closed = CommandBar(open: false, query: "");

  CommandBar openedWith(String? prefill, {bool standalone = false}) =>
      CommandBar(
        open: true,
        query: prefill ?? "",
        generation: generation + 1,
        standalone: standalone,
      );

  CommandBar get closedKeepingGeneration =>
      closed.copyWith(generation: generation);

  CommandResult? get chosen => !fresh || results.isEmpty
      ? null
      : results[selected.clamp(0, results.length - 1)];

  CommandBar moved(int by) => copyWith(
    selected: results.isEmpty ? 0 : (selected + by) % results.length,
  );

  CommandBar typed(String text) =>
      copyWith(query: text, selected: 0, fresh: false);

  CommandBar indexed(SearchEntries loaded) => copyWith(index: loaded);

  CommandBar found(IList<CommandResult> found) =>
      copyWith(results: found, selected: 0, fresh: true);

  /// The index's results for the query, followed by the search suggestions
  /// already shown until the ones for this query arrive, so the list keeps its
  /// length while typing instead of collapsing and growing on every key.
  CommandBar get searched {
    final local = index?.resultsFor(query) ?? const IListConst([]);
    if (query.trim().isEmpty) {
      return found(local);
    }
    final ids = local.map((result) => result.id).toSet();
    return found(
      local.addAll(_suggestions.where((result) => !ids.contains(result.id))),
    );
  }

  CommandBar suggested(IList<String> suggestions) {
    final kept = results.removeWhere(
      (result) => result.kind == ResultKind.suggestion,
    );
    final ids = kept.map((result) => result.id).toSet();
    return copyWith(
      results: kept.addAll([
        for (final text in suggestions)
          if (!ids.contains("search:$text"))
            CommandResult(
              id: "search:$text",
              kind: ResultKind.suggestion,
              title: text,
            ),
      ]),
    );
  }

  Iterable<CommandResult> get _suggestions =>
      results.where((result) => result.kind == ResultKind.suggestion);
}
