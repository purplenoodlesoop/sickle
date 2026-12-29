import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/item_tree.dart";

extension FolderChanges on State {
  State creatingFolder(Folder folder, String space, Placement at) =>
      updatingSpace(
        space,
        (s) => s.withPinned(s.pinned.inserting(Item.folder(folder), at)),
      );

  (Space, Folder)? folderIn(String id) {
    for (final space in spaces) {
      final folder = space.pinned.folder(id);
      if (folder != null) {
        return (space, folder);
      }
    }
    return null;
  }

  State updatingFolder(String id, Folder Function(Folder) transform) =>
      copyWith(
        spaces: spaces
            .map((s) => s.withPinned(s.pinned.updatingFolder(id, transform)))
            .toIList(),
      );

  State deletingFolder(String id, DateTime now) {
    final found = folderIn(id);
    if (found == null) {
      return this;
    }
    final (space, folder) = found;
    return updatingSpace(
      space.id,
      (s) => s.withPinned(s.pinned.removingFolder(id)),
    ).withArchive(
      archive.addAll(
        folder.tabs.map(
          (tab) => ArchivedTab(tab: tab, space: space.id, archivedAt: now),
        ),
      ),
    );
  }

  State movingFolder(String id, String spaceId, Placement placement) {
    final found = folderIn(id);
    final into = switch (placement.slot) {
      FolderSlot(:final id) => id,
      RootSlot() => "",
    };
    if (found == null || found.$2.items.containsFolder(into) || into == id) {
      return this;
    }
    final target =
        space(spaceId)?.pinned.adjusted(placement, removing: id) ?? placement;
    return copyWith(
      spaces: spaces
          .map((s) => s.withPinned(s.pinned.removingFolder(id)))
          .toIList(),
    ).updatingSpace(
      spaceId,
      (s) => s.withPinned(s.pinned.inserting(Item.folder(found.$2), target)),
    );
  }
}
