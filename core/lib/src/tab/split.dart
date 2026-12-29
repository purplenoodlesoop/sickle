import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/tab/tab.dart";

part "split.freezed.dart";
part "split.g.dart";

enum SplitLayout { row, grid }

@freezed
abstract class Split with _$Split {
  const Split._();

  const factory Split({
    required String id,
    required IList<Tab> panes,
    @Default(SplitLayout.row) SplitLayout layout,
    String? focused,
    @Default(IListConst([])) IList<double> fractions,
  }) = _Split;

  factory Split.of(String id, IList<Tab> panes) =>
      Split(id: id, panes: panes, focused: panes.firstOrNull?.id);

  factory Split.fromJson(Map<String, Object?> json) => _$SplitFromJson(json);

  static const capacity = 4;

  bool get hasRoom => panes.length < capacity;

  Tab? pane(String id) => panes.where((tab) => tab.id == id).firstOrNull;

  Split adding(Tab tab) => !hasRoom || pane(tab.id) != null
      ? this
      : copyWith(panes: panes.add(tab), fractions: const IListConst([]));

  Split removing(String id) {
    final rest = panes.removeWhere((tab) => tab.id == id);
    return copyWith(
      panes: rest,
      fractions: const IListConst([]),
      focused: focused == id ? rest.firstOrNull?.id : focused,
    );
  }

  Split focusing(String id) => pane(id) == null ? this : copyWith(focused: id);

  Split laidOut(SplitLayout layout) =>
      copyWith(layout: layout, fractions: const IListConst([]));

  Split withFractions(IList<double> fractions) =>
      copyWith(fractions: fractions);

  Split mappingPanes(Tab Function(Tab) transform) =>
      copyWith(panes: panes.map(transform).toIList());

  Tab? get focusedPane =>
      (focused == null ? null : pane(focused!)) ?? panes.firstOrNull;
}
