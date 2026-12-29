import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:json_annotation/json_annotation.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/tab.dart";

class TodayItems implements JsonConverter<IList<Item>, List<Object?>> {
  const TodayItems();

  static const _kinds = {"tab", "folder", "split"};

  @override
  IList<Item> fromJson(List<Object?> json) => json
      .cast<Map<String, Object?>>()
      .map(
        (entry) => entry.keys.any(_kinds.contains)
            ? Item.fromJson(entry)
            : Item.tab(Tab.fromJson(entry)),
      )
      .toIList();

  @override
  List<Object?> toJson(IList<Item> items) =>
      items.map((item) => item.toJson()).toList();
}
