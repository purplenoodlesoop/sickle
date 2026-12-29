import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

typedef Recency = ({String id, DateTime at});

extension ItemTree on IList<Item> {
  IList<Tab> get allTabs => expand((item) => item.tabs).toIList();

  IList<String> get selectableIds => expand(
    (item) => switch (item) {
      TabItem(:final tab) => [tab.id],
      SplitItem(:final split) => [split.id],
      FolderItem(:final folder) => folder.items.selectableIds,
    },
  ).toIList();

  Tab? tab(String id) => allTabs.where((tab) => tab.id == id).firstOrNull;

  bool containsTab(String id) => tab(id) != null;

  IList<Item> revealing(String id) => map((item) {
    final folder = item.asFolder;
    if (folder == null ||
        !(folder.items.containsTab(id) ||
            folder.items.splitContaining(id) != null)) {
      return item;
    }
    return Item.folder(folder.expanded.withItems(folder.items.revealing(id)));
  }).toIList();

  Split? split(String id) {
    for (final item in this) {
      final found = switch (item) {
        SplitItem(:final split) when split.id == id => split,
        FolderItem(:final folder) => folder.items.split(id),
        _ => null,
      };
      if (found != null) {
        return found;
      }
    }
    return null;
  }

  Split? splitContaining(String pane) {
    for (final item in this) {
      final found = switch (item) {
        SplitItem(:final split) when split.pane(pane) != null => split,
        FolderItem(:final folder) => folder.items.splitContaining(pane),
        _ => null,
      };
      if (found != null) {
        return found;
      }
    }
    return null;
  }

  Folder? folder(String id) {
    for (final item in this) {
      if (item case FolderItem(:final folder)) {
        if (folder.id == id) {
          return folder;
        }
        final inner = folder.items.folder(id);
        if (inner != null) {
          return inner;
        }
      }
    }
    return null;
  }

  bool containsFolder(String id) => folder(id) != null;

  IList<Item> mapTabs(Tab Function(Tab) transform) => map(
    (item) => switch (item) {
      TabItem(:final tab) => Item.tab(transform(tab)),
      FolderItem(:final folder) => Item.folder(
        folder.withItems(folder.items.mapTabs(transform)),
      ),
      SplitItem(:final split) => Item.split(split.mappingPanes(transform)),
    },
  ).toIList();

  IList<Item> updatingTab(String id, Tab Function(Tab) transform) =>
      mapTabs((tab) => tab.id == id ? transform(tab) : tab);

  IList<Item> updatingFolder(String id, Folder Function(Folder) transform) =>
      map(
        (item) => switch (item) {
          FolderItem(:final folder) when folder.id == id => Item.folder(
            transform(folder),
          ),
          FolderItem(:final folder) => Item.folder(
            folder.withItems(folder.items.updatingFolder(id, transform)),
          ),
          _ => item,
        },
      ).toIList();

  IList<Item> updatingSplit(String id, Split Function(Split) transform) => map(
    (item) => switch (item) {
      SplitItem(:final split) when split.id == id => Item.split(
        transform(split),
      ),
      FolderItem(:final folder) => Item.folder(
        folder.withItems(folder.items.updatingSplit(id, transform)),
      ),
      _ => item,
    },
  ).toIList();

  IList<Item> removingTab(String id) => expand<Item>(
    (item) => switch (item) {
      TabItem(:final tab) => tab.id == id ? const [] : [item],
      FolderItem(:final folder) => [
        Item.folder(folder.withItems(folder.items.removingTab(id))),
      ],
      SplitItem(:final split) =>
        split.id == id ? const [] : [?collapsed(split.removing(id))],
    },
  ).toIList();

  static Item? collapsed(Split split) => switch (split.panes.length) {
    0 => null,
    1 => Item.tab(split.panes.first),
    _ => Item.split(split),
  };

  IList<Item> removingFolder(String id) => expand<Item>(
    (item) => switch (item) {
      FolderItem(:final folder) when folder.id == id => const [],
      FolderItem(:final folder) => [
        Item.folder(folder.withItems(folder.items.removingFolder(id))),
      ],
      _ => [item],
    },
  ).toIList();

  IList<Item> replacing(String id, Item? replacement) => expand<Item>((item) {
    if (item.id == id) {
      return [?replacement];
    }
    if (item case FolderItem(:final folder)) {
      return [
        Item.folder(folder.withItems(folder.items.replacing(id, replacement))),
      ];
    }
    return [item];
  }).toIList();

  IList<Item> inserting(Item item, Placement placement) =>
      switch (placement.slot) {
        RootSlot() => insert(placement.index.clamp(0, length), item),
        FolderSlot(:final id) => updatingFolder(
          id,
          (folder) => folder.withItems(
            folder.items.inserting(
              item,
              Placement(const Slot.root(), placement.index),
            ),
          ),
        ),
      };

  Placement adjusted(Placement placement, {required String removing}) {
    final before = placementOf(removing);
    if (before == null ||
        before.slot != placement.slot ||
        before.index >= placement.index) {
      return placement;
    }
    return Placement(placement.slot, placement.index - 1);
  }

  Placement? placementOf(String id, {Slot slot = const Slot.root()}) {
    for (final (index, item) in indexed) {
      if (item.id == id) {
        return Placement(slot, index);
      }
      if (item case FolderItem(:final folder)) {
        final inner = folder.items.placementOf(
          id,
          slot: Slot.folder(folder.id),
        );
        if (inner != null) {
          return inner;
        }
      }
    }
    return null;
  }

  IList<Recency> get recency => expand<Recency>(
    (item) => switch (item) {
      TabItem(:final tab) => [(id: tab.id, at: tab.activatedAt)],
      SplitItem(:final split) => [
        (
          id: split.id,
          at: split.panes
              .map((pane) => pane.activatedAt)
              .fold(_distantPast, (a, b) => b.isAfter(a) ? b : a),
        ),
      ],
      FolderItem(:final folder) => folder.items.recency,
    },
  ).toIList();

  static final _distantPast = DateTime.utc(1);
}

extension Stepping on IList<String> {
  String? stepped({required String? from, required int by}) {
    if (isEmpty) {
      return null;
    }
    final index = from == null ? -1 : indexOf(from);
    if (index < 0) {
      return by > 0 ? first : last;
    }
    return this[(index + by + length) % length];
  }
}
