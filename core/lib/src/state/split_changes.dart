import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/state/folder_changes.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/item_tree.dart";
import "package:sickle_core/src/tab/split.dart";

extension SplitChanges on State {
  State creatingSplit(String first, String second, String id) {
    final space = spaceContaining(first);
    final anchor = space?.tab(first);
    final joined = tab(second);
    if (first == second ||
        space == null ||
        anchor == null ||
        joined == null ||
        splitContaining(first) != null ||
        splitContaining(second) != null) {
      return this;
    }
    final split = Split.of(id, IList([anchor.unpinned, joined.unpinned]));
    return removingTab(second).updatingSpace(
      space.id,
      (s) => s
          .withToday(s.today.replacing(first, Item.split(split)))
          .withPinned(s.pinned.replacing(first, Item.split(split)))
          .selecting(split.id),
    );
  }

  State addingToSplit(String id, String splitId) {
    final tab = this.tab(id);
    final existing = split(splitId);
    if (tab == null ||
        existing == null ||
        !existing.hasRoom ||
        existing.pane(id) != null) {
      return this;
    }
    return removingTab(id).updatingSplitEverywhere(
      splitId,
      (s) => s.adding(tab.unpinned).focusing(id),
    );
  }

  State popping(String pane) {
    final space = spaceContaining(pane);
    final split = space?.splitContaining(pane);
    final tab = split?.pane(pane);
    if (space == null || split == null || tab == null) {
      return this;
    }
    return updatingSpace(space.id, (current) {
      final item = Item.tab(tab);
      final inPinned = current.pinned.placementOf(split.id);
      final inToday = current.today.placementOf(split.id);
      final next = current.removingTab(pane);
      if (inPinned != null) {
        return next
            .withPinned(
              next.pinned.inserting(
                item,
                Placement(inPinned.slot, inPinned.index + 1),
              ),
            )
            .selecting(pane);
      }
      if (inToday != null) {
        return next
            .withToday(
              next.today.inserting(
                item,
                Placement(const Slot.root(), inToday.index + 1),
              ),
            )
            .selecting(pane);
      }
      return next.withToday(next.today.insert(0, item)).selecting(pane);
    });
  }

  State focusing(String pane, DateTime now) {
    final space = spaceContaining(pane);
    final split = space?.splitContaining(pane);
    if (space == null || split == null) {
      return this;
    }
    return stamping([pane], now).updatingSpace(
      space.id,
      (s) => s
          .updatingSplit(split.id, (sp) => sp.focusing(pane))
          .selecting(split.id),
    );
  }

  State splittingFolder(String id) {
    final found = folderIn(id);
    if (found == null) {
      return this;
    }
    final (space, folder) = found;
    final count = folder.tabs.length;
    if (count < 2 ||
        count > Split.capacity ||
        !folder.items.every((item) => item.asTab != null)) {
      return this;
    }
    final split = Split.of(id, folder.tabs);
    return updatingSpace(
      space.id,
      (s) => s
          .withPinned(s.pinned.replacing(id, Item.split(split)))
          .selecting(split.id),
    );
  }

  State folding(String id) {
    final space = spaces.where((s) => s.split(id) != null).firstOrNull;
    final split = space?.split(id);
    if (space == null || split == null) {
      return this;
    }
    final folder = Folder(
      id: id,
      name: split.panes.firstOrNull?.displayTitle ?? "Split",
      items: split.panes.map((p) => Item.tab(p.pinned)).toIList(),
    );
    return updatingSpace(space.id, (current) {
      if (current.pinned.split(id) != null) {
        return current
            .withPinned(current.pinned.replacing(id, Item.folder(folder)))
            .selecting(null);
      }
      return current
          .withToday(current.today.replacing(id, null))
          .withPinned(current.pinned.add(Item.folder(folder)))
          .selecting(null);
    });
  }
}
