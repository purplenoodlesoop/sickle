import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/json/payload.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

part "item.freezed.dart";
part "item.g.dart";

@freezed
abstract class Folder with _$Folder {
  const Folder._();

  const factory Folder({
    required String id,
    required String name,
    @Default(false) bool collapsed,
    @Default(IListConst([])) IList<Item> items,
  }) = _Folder;

  factory Folder.fromJson(Map<String, Object?> json) => _$FolderFromJson(json);

  Folder renamed(String name) => copyWith(name: name);

  Folder get toggled => copyWith(collapsed: !collapsed);

  Folder get expanded => copyWith(collapsed: false);

  Folder withItems(IList<Item> items) => copyWith(items: items);

  IList<Tab> get tabs => items.expand((item) => item.tabs).toIList();
}

@Freezed(fromJson: false, toJson: false)
sealed class Item with _$Item {
  const Item._();

  const factory Item.tab(Tab tab) = TabItem;
  const factory Item.folder(Folder folder) = FolderItem;
  const factory Item.split(Split split) = SplitItem;

  factory Item.fromJson(Map<String, Object?> json) =>
      ItemWire.fromJson(json).item;

  Map<String, Object?> toJson() => ItemWire.of(this).toJson();

  IList<Tab> get tabs => switch (this) {
    TabItem(:final tab) => IList([tab]),
    FolderItem(:final folder) => folder.tabs,
    SplitItem(:final split) => split.panes,
  };

  Tab? get asTab => switch (this) {
    TabItem(:final tab) => tab,
    _ => null,
  };

  Folder? get asFolder => switch (this) {
    FolderItem(:final folder) => folder,
    _ => null,
  };

  Split? get asSplit => switch (this) {
    SplitItem(:final split) => split,
    _ => null,
  };

  String get id => switch (this) {
    TabItem(:final tab) => tab.id,
    FolderItem(:final folder) => folder.id,
    SplitItem(:final split) => split.id,
  };
}

@freezed
abstract class ItemWire with _$ItemWire {
  const ItemWire._();

  const factory ItemWire({
    Payload<Tab>? tab,
    Payload<Folder>? folder,
    Payload<Split>? split,
  }) = _ItemWire;

  factory ItemWire.of(Item item) => switch (item) {
    TabItem(:final tab) => ItemWire(tab: Payload(tab)),
    FolderItem(:final folder) => ItemWire(folder: Payload(folder)),
    SplitItem(:final split) => ItemWire(split: Payload(split)),
  };

  factory ItemWire.fromJson(Map<String, Object?> json) =>
      _$ItemWireFromJson(json);

  Item get item =>
      tab.let((p) => Item.tab(p.value)) ??
      folder.let((p) => Item.folder(p.value)) ??
      split.let((p) => Item.split(p.value)) ??
      (throw const FormatException("an item is a tab, folder or split"));
}

@freezed
sealed class Slot with _$Slot {
  const factory Slot.root() = RootSlot;
  const factory Slot.folder(String id) = FolderSlot;
}

@freezed
abstract class Placement with _$Placement {
  const factory Placement(Slot slot, int index) = _Placement;
}

extension Let<T extends Object> on T? {
  R? let<R>(R Function(T) transform) {
    final value = this;
    return value == null ? null : transform(value);
  }
}
