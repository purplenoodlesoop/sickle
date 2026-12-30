import "package:caffeine/caffeine.dart";
import "package:sickle_core/src/browser/organising.dart";
import "package:sickle_core/src/browser/space_events.dart";
import "package:sickle_core/src/state/archive_changes.dart";
import "package:sickle_core/src/state/space_changes.dart";
import "package:sickle_core/src/state/state.dart";

extension SpaceRules<T> on StoreAcc<T> {
  void followArchive(T Function(State) part) {
    follow(tabArchived, (s, e) => s.archiving(e.id, e.at), part);
    follow(tabRestored, (s, e) => s.restoring(e.id, e.at), part);
    follow(
      archivedRemoved,
      (s, id) => s.withArchive(s.archive.removeWhere((a) => a.tab.id == id)),
      part,
    );
    follow(minuteTicked, (s, e) {
      final busy = e.playing.addAll(e.holding);
      final next = s
          .copyWith(loaded: s.loaded.addAll(e.live))
          .ticking(e.at, live: e.live, busy: busy);
      return next.unloading(
        next.idle(
          e.live,
          playing: busy,
          at: e.at,
          constrained: e.constrained,
          strain: e.strain,
        ),
      );
    }, part);
  }

  void followSpaces(T Function(State) part) {
    follow(spaceCreated, (s, space) => s.creatingSpace(space), part);
    follow(
      spaceRenamed,
      (s, e) => s.updatingSpace(e.id, (x) => x.renamed(e.name)),
      part,
    );
    follow(
      spaceIconSet,
      (s, e) => s.updatingSpace(e.id, (x) => x.withIcon(e.icon)),
      part,
    );
    follow(spacesReordered, (s, order) => s.reorderingSpaces(order), part);
    follow(spaceArchived, (s, id) => s.archivingSpace(id), part);
    follow(
      spaceRestored,
      (s, id) => s.updatingSpace(id, (x) => x.withArchived(archived: false)),
      part,
    );
    follow(
      archiveIntervalSet,
      (s, e) => s.updatingSpace(e.id, (x) => x.archivingAfter(e.interval)),
      part,
    );
    follow(
      sidebarWidthSet,
      (s, e) => s.updatingSpace(e.id, (x) => x.withSidebarWidth(e.width)),
      part,
    );
    follow(
      peekSet,
      (s, e) =>
          s.updatingSpace(e.id, (x) => x.isPrivate ? x : x.peeking(e.scope)),
      part,
    );
    follow(
      themeSet,
      (s, e) =>
          s.updatingSpace(e.id, (x) => x.isPrivate ? x : x.themed(e.theme)),
      part,
    );
    follow(spaceShown, (s, id) => s.showing(id), part);
    follow(spaceHidden, (s, id) => s.hiding(id), part);
    follow(spaceActivated, (s, id) => s.activating(id), part);
    follow(spaceReplaced, (s, e) => s.hiding(e.id).showing(e.by), part);
    follow(spaceRemoved, (s, id) => s.removingSpace(id), part);
  }
}
