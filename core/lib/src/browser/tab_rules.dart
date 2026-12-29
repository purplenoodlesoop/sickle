import "package:caffeine/caffeine.dart";
import "package:sickle_core/src/browser/organising.dart";
import "package:sickle_core/src/browser/tab_events.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/folder_changes.dart";
import "package:sickle_core/src/state/split_changes.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/state/tab_changes.dart";

extension TabRules<T> on StoreAcc<T> {
  void followTabs(T Function(State) part) {
    follow(stateLoaded, (_, loaded) => loaded, part);
    follow(stateSynced, (_, synced) => synced, part);
    follow(
      tabOpened,
      (s, e) => s.opening(e.tab, e.space, select: e.select).loading(e.tab.id),
      part,
    );
    follow(tabSelected, (s, e) => s.selecting(e.id, e.at), part);
    follow(tabClosed, (s, e) {
      final panes = s.split(e.id)?.panes.map((p) => p.id) ?? [e.id];
      return s.closing(e.id, e.at, live: e.live).unloading(panes);
    }, part);
    follow(tabRemoved, (s, id) => s.removing(id), part);
    follow(
      pinToggled,
      (s, id) => s.tierOf(id) == Tier.pinned ? s.unpinning(id) : s.pinning(id),
      part,
    );
    follow(
      favoriteToggled,
      (s, e) => s.tierOf(e.id) == Tier.favorites
          ? s.unfavoriting(e.id, e.into)
          : s.favoriting(e.id),
      part,
    );
    follow(
      tabNavigated,
      (s, e) =>
          s.updatingTab(e.id, (t) => t.navigatedTo(e.url, title: e.title)),
      part,
    );
    follow(
      tabTitled,
      (s, e) => s.updatingTab(e.id, (t) => t.titled(e.title)),
      part,
    );
    follow(
      tabScrolled,
      (s, e) => s.updatingTab(e.id, (t) => t.scrolledTo(e.y)),
      part,
    );
    follow(
      tabRenamed,
      (s, e) => s.updatingTab(e.id, (t) => t.renamed(e.name)),
      part,
    );
    follow(
      emojiSet,
      (s, e) => s.updatingTab(e.id, (t) => t.withEmoji(e.emoji)),
      part,
    );
    follow(
      iconFound,
      (s, e) => s.updatingTab(e.id, (t) => t.withIcon(e.url)),
      part,
    );
    follow(tabPinned, (s, id) => s.pinning(id), part);
    follow(tabUnpinned, (s, id) => s.unpinning(id), part);
    follow(tabFavorited, (s, id) => s.favoriting(id), part);
    follow(favoriteReordered, (s, e) => s.reorderingFavorite(e.id, e.to), part);
    follow(tabUnfavorited, (s, e) => s.unfavoriting(e.id, e.into), part);
    follow(homeSet, (s, id) => s.updatingTab(id, (t) => t.homeSetHere), part);
    follow(tabMoved, (s, e) => s.moving(e.id, e.space, e.to), part);
    follow(
      tabMovedToToday,
      (s, e) => s.movingToToday(e.id, e.space, e.index),
      part,
    );
    follow(tabMovedToSpace, (s, e) => s.movingToSpace(e.id, e.space), part);
    follow(homeReset, (s, id) => s.resettingHome(id), part);
  }

  void followFolders(T Function(State) part) {
    follow(
      folderCreated,
      (s, e) => s.creatingFolder(e.folder, e.space, e.at),
      part,
    );
    follow(
      folderRenamed,
      (s, e) => s.updatingFolder(e.id, (f) => f.renamed(e.name)),
      part,
    );
    follow(
      folderToggled,
      (s, id) => s.updatingFolder(id, (f) => f.toggled),
      part,
    );
    follow(folderDeleted, (s, e) => s.deletingFolder(e.id, e.at), part);
    follow(folderMoved, (s, e) => s.movingFolder(e.id, e.space, e.to), part);
  }

  void followSplits(T Function(State) part) {
    follow(
      splitCreated,
      (s, e) => s.creatingSplit(e.first, e.second, e.id),
      part,
    );
    follow(addedToSplit, (s, e) => s.addingToSplit(e.tab, e.split), part);
    follow(panePopped, (s, pane) => s.popping(pane), part);
    follow(paneFocused, (s, e) => s.focusing(e.pane, e.at), part);
    follow(
      splitLaidOut,
      (s, e) =>
          s.updatingSplitEverywhere(e.split, (sp) => sp.laidOut(e.layout)),
      part,
    );
    follow(
      splitResized,
      (s, e) => s.updatingSplitEverywhere(
        e.split,
        (sp) => sp.withFractions(e.fractions),
      ),
      part,
    );
    follow(folderSplit, (s, id) => s.splittingFolder(id), part);
    follow(splitFolded, (s, id) => s.folding(id), part);
  }
}
