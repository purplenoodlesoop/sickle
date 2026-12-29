import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/archive_changes.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/item_tree.dart";
import "package:sickle_core/src/tab/tab.dart";

extension TabChanges on State {
  State opening(Tab tab, String space, {required bool select}) =>
      updatingSpace(space, (s) {
        final next = s.withToday(s.today.add(Item.tab(tab)));
        return select ? next.selecting(tab.id) : next;
      });

  State resettingHome(String id) => updatingTab(id, (t) {
    final home = t.home;
    return home == null ? t : t.navigatedTo(home, title: t.title);
  });

  State selecting(String id, DateTime now) {
    final stamped = stamping(split(id)?.panes.map((p) => p.id) ?? [id], now);
    final space = spaceContaining(id);
    if (space != null) {
      return stamped.updatingSpace(
        space.id,
        (s) => s.selecting(id).revealing(id),
      );
    }
    final active = session.activeSpace;
    if (favorites.any((t) => t.id == id) && active != null) {
      return stamped.updatingSpace(active, (s) => s.selecting(id));
    }
    return stamped;
  }

  State closing(String id, DateTime now, {required ISet<String> live}) {
    final space = spaceContaining(id);
    if (space == null) {
      return deselectingEverywhere(id, live);
    }
    if (space.isPrivate) {
      return removing(id);
    }
    final split = space.split(id);
    final closed = {...?split?.panes.map((p) => p.id), id};
    final next = deselecting(id, space, live.removeAll(closed));
    if (split == null) {
      return space.tierOf(id) == Tier.today ? next.archiving(id, now) : next;
    }
    final emptied = next.updatingSpace(
      space.id,
      (s) => s.withToday(s.today.replacing(id, null)),
    );
    return split.panes.fold(
      emptied,
      (state, pane) => space.tierOf(id) == Tier.today
          ? state.withArchive(
              state.archive.add(
                ArchivedTab(tab: pane, space: space.id, archivedAt: now),
              ),
            )
          : state.updatingSpace(
              space.id,
              (s) => s.withPinned(
                s.pinned.replacing(
                  id,
                  Item.folder(
                    Folder(
                      id: id,
                      name: pane.displayTitle,
                      items: split.panes
                          .map((p) => Item.tab(p.pinned))
                          .toIList(),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  State removing(String id) {
    final space = spaceContaining(id);
    if (space == null) {
      return removingTab(id);
    }
    return deselecting(id, space, null).removingTab(id);
  }

  State deselecting(String id, Space space, ISet<String>? live) {
    if (space.selected != id) {
      return this;
    }
    return updatingSpace(
      space.id,
      (s) => s.selecting(space.mostRecent(among: live, except: id)),
    );
  }

  State deselectingEverywhere(String id, ISet<String> live) => copyWith(
    spaces: spaces
        .map(
          (s) => s.selected == id
              ? s.selecting(s.mostRecent(among: live, except: id))
              : s,
        )
        .toIList(),
  );

  State pinning(String id) {
    final space = spaceContaining(id);
    if (space == null || space.tierOf(id) != Tier.today) {
      return this;
    }
    final split = space.split(id);
    if (split != null) {
      final pinned = split.mappingPanes((t) => t.pinned);
      return updatingSpace(
        space.id,
        (s) => s
            .withToday(s.today.replacing(id, null))
            .withPinned(s.pinned.add(Item.split(pinned))),
      );
    }
    final tab = space.tab(id);
    if (tab == null) {
      return this;
    }
    return updatingSpace(
      space.id,
      (s) => s
          .withToday(s.today.removingTab(id))
          .withPinned(s.pinned.add(Item.tab(tab.pinned))),
    );
  }

  State unpinning(String id) {
    final space = spaceContaining(id);
    final tab = space?.tab(id);
    if (space == null || tab == null || space.tierOf(id) != Tier.pinned) {
      return this;
    }
    return updatingSpace(
      space.id,
      (s) => s
          .withPinned(s.pinned.removingTab(id))
          .withToday(s.today.insert(0, Item.tab(tab.unpinned))),
    );
  }

  State favoriting(String id) {
    final tab = this.tab(id);
    if (tab == null ||
        tierOf(id) == Tier.favorites ||
        (spaceContaining(id)?.isPrivate ?? false)) {
      return this;
    }
    return removingTab(id).withFavorites(favorites.add(tab.pinned));
  }

  State reorderingFavorite(String id, int index) {
    final from = favorites.indexWhere((t) => t.id == id);
    if (from < 0) {
      return this;
    }
    final rest = favorites.removeAt(from);
    final target = (index > from ? index - 1 : index).clamp(0, rest.length);
    return withFavorites(rest.insert(target, favorites[from]));
  }

  State unfavoriting(String id, String into) {
    final tab = favorites.where((t) => t.id == id).firstOrNull;
    if (tab == null) {
      return this;
    }
    return withFavorites(
      favorites.removeWhere((t) => t.id == id),
    ).updatingSpace(
      into,
      (s) => s.withToday(s.today.insert(0, Item.tab(tab.unpinned))),
    );
  }

  State moving(String id, String spaceId, Placement placement) {
    final tab = this.tab(id);
    if (tab == null) {
      return this;
    }
    final keep = space(spaceId)?.selected == id;
    final target =
        space(spaceId)?.pinned.adjusted(placement, removing: id) ?? placement;
    return removingTab(id).updatingSpace(spaceId, (s) {
      final next = s.withPinned(
        s.pinned.inserting(Item.tab(tab.pinned), target),
      );
      return keep ? next.selecting(id) : next;
    });
  }

  State movingToToday(String id, String spaceId, int index) {
    final tab = this.tab(id);
    if (tab == null) {
      return this;
    }
    final keep = space(spaceId)?.selected == id;
    final placement = Placement(const Slot.root(), index);
    final target =
        space(spaceId)?.today.adjusted(placement, removing: id) ?? placement;
    return removingTab(id).updatingSpace(spaceId, (s) {
      final next = s.withToday(
        s.today.inserting(Item.tab(tab.unpinned), target),
      );
      return keep ? next.selecting(id) : next;
    });
  }

  State movingToSpace(String id, String spaceId) {
    final tab = this.tab(id);
    if (tab == null || spaceContaining(id)?.id == spaceId) {
      return this;
    }
    return removingTab(id).updatingSpace(
      spaceId,
      (s) => s.withToday(s.today.insert(0, Item.tab(tab.unpinned))),
    );
  }
}
