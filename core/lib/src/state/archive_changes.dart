import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/state/strain.dart";
import "package:sickle_core/src/state/tab_changes.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/tab.dart";

extension ArchiveChanges on State {
  static const shownRestamp = Duration(minutes: 5);

  static const constrainedDivisor = 4;

  State archiving(String id, DateTime now) {
    final tab = this.tab(id);
    if (tab == null) {
      return this;
    }
    if (spaceContaining(id)?.isPrivate ?? false) {
      return removing(id);
    }
    final home =
        spaceContaining(id)?.id ??
        session.activeSpace ??
        liveSpaces.firstOrNull?.id;
    if (home == null) {
      return this;
    }
    return removingTab(id).withArchive(
      archive.add(ArchivedTab(tab: tab, space: home, archivedAt: now)),
    );
  }

  State restoring(String id, DateTime now) {
    final entry = archive.where((e) => e.tab.id == id).firstOrNull;
    if (entry == null) {
      return this;
    }
    final target = space(entry.space)?.id ?? liveSpaces.firstOrNull?.id;
    if (target == null) {
      return this;
    }
    final tab = entry.tab.unpinned.activeAt(now);
    return withArchive(
      archive.removeWhere((e) => e.tab.id == id),
    ).updatingSpace(
      target,
      (s) => s.withToday(s.today.insert(0, Item.tab(tab))).selecting(tab.id),
    );
  }

  State ticking(
    DateTime now, {
    required ISet<String> live,
    required ISet<String> busy,
  }) {
    var next = stampingShown(now);
    for (final space in spaces) {
      final after = space.archiveAfter.after;
      if (after == null) {
        continue;
      }
      bool expired(Tab tab) =>
          tab.id != space.selected &&
          !tab.isLocalhost &&
          !busy.contains(tab.id) &&
          now.difference(tab.activatedAt) > after;
      for (final item in space.today) {
        switch (item) {
          case TabItem(:final tab) when expired(tab):
            next = next.archiving(tab.id, now);
          case SplitItem(:final split)
              when split.id != space.selected && split.panes.every(expired):
            next = next.closing(split.id, now, live: live);
          default:
            break;
        }
      }
    }
    final retention = Duration(days: settings.archiveRetentionDays);
    return next.withArchive(
      next.archive
          .where((e) => now.difference(e.archivedAt) <= retention)
          .toIList(),
    );
  }

  State stampingShown(DateTime now) {
    final stale = shownTabs.ordered.where((id) {
      final tab = this.tab(id);
      return tab != null && now.difference(tab.activatedAt) > shownRestamp;
    });
    return stale.isEmpty ? this : stamping(stale, now);
  }

  /// How long a page that takes too much, or any while memory is short, stays
  /// awake after it was last shown.
  static const strainedAfter = Duration(minutes: 10);

  IList<String> idle(
    ISet<String> live, {
    required ISet<String> playing,
    required DateTime at,
    bool constrained = false,
    Strain strain = noStrain,
  }) {
    final divisor = constrained ? constrainedDivisor : 1;
    return live.removeAll(shownTabs).removeAll(playing).ordered.where((id) {
      final tab = this.tab(id);
      if (tab == null) {
        return false;
      }
      final unseen = at.difference(tab.activatedAt);
      if (strain.shortage == Shortage.critical) {
        return true;
      }
      if (unseen > strainedAfter &&
          (strain.shortage != Shortage.none || strain.heavy.contains(id))) {
        return true;
      }
      final limit = switch (tierOf(id)) {
        Tier.favorites || null => null,
        Tier.pinned => settings.discardPinnedAfter,
        Tier.today => settings.discardTodayAfter / divisor,
      };
      return limit != null && unseen.inMicroseconds / 1e6 > limit;
    }).toIList();
  }

  /// The pages in sight that are started anew: far too heavy, and nobody is
  /// there to see it.
  IList<String> outgrown(ISet<String> busy, Strain strain) => strain.away
      ? shownTabs.intersection(strain.huge).removeAll(busy).ordered
      : const IListConst([]);
}
