import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/item_tree.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

extension Merging on State {
  State adopting(State shared) {
    final mine = {
      for (final tab in favorites.addAll(spaces.expand((space) => space.tabs)))
        tab.id: tab,
    };
    Tab keep(Tab tab) => switch (mine[tab.id]) {
      final local? => tab.copyWith(
        scrollY: local.scrollY,
        iconUrl: tab.iconUrl ?? local.iconUrl,
      ),
      null => tab,
    };
    final localSpaces = {for (final space in spaces) space.id: space};
    final synced = [
      for (final space in shared.spaces)
        space.copyWith(
          pinned: space.pinned
              .mapTabs(keep)
              .keepingLocal(localSpaces[space.id]?.pinned),
          today: space.today
              .mapTabs(keep)
              .keepingLocal(localSpaces[space.id]?.today),
          selected: localSpaces[space.id]?.selected,
          sidebarWidth: localSpaces[space.id]?.sidebarWidth,
        ),
    ];
    final private = spaces.where((space) => space.isPrivate);
    final all = [...synced, ...private].toIList();
    final ids = all.map((space) => space.id).toISet();
    final open = session.openSpaces.where(ids.contains).toIList();
    final active = session.activeSpace;
    return copyWith(
      spaces: all,
      favorites: shared.favorites.map(keep).toIList(),
      archive: shared.archive,
      rules: shared.rules,
      history: shared.history.take(settings.historyLimit).toIList(),
      session: session.copyWith(
        openSpaces: open.isEmpty && all.isNotEmpty
            ? IList([all.first.id])
            : open,
        activeSpace: active != null && ids.contains(active)
            ? active
            : all.firstOrNull?.id,
      ),
    );
  }
}

extension on IList<Item> {
  IList<Item> keepingLocal(IList<Item>? local) {
    if (local == null) {
      return this;
    }
    return map(
      (item) => switch (item) {
        SplitItem(:final split) => Item.split(
          split.focusedLike(local.split(split.id)),
        ),
        FolderItem(:final folder) => Item.folder(
          folder
              .withItems(folder.items.keepingLocal(local))
              .copyWith(
                collapsed:
                    local.folder(folder.id)?.collapsed ?? folder.collapsed,
              ),
        ),
        TabItem() => item,
      },
    ).toIList();
  }
}

extension on Split {
  Split focusedLike(Split? local) {
    final focus = local?.focused;
    return focus != null && pane(focus) != null
        ? copyWith(focused: focus)
        : this;
  }
}
