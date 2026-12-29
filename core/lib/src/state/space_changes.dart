import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";

extension SpaceChanges on State {
  State creatingSpace(Space space) => copyWith(spaces: spaces.add(space));

  State reorderingSpaces(IList<String> order) => copyWith(
    spaces: order
        .map(space)
        .nonNulls
        .followedBy(spaces.where((s) => !order.contains(s.id)))
        .toIList(),
  );

  State archivingSpace(String id) => liveSpaces.length > 1
      ? updatingSpace(id, (s) => s.withArchived(archived: true)).hiding(id)
      : this;

  State removingSpace(String id) => hiding(id).copyWith(
    spaces: spaces.removeWhere((s) => s.id == id),
    archive: archive.removeWhere((e) => e.space == id),
  );

  State activating(String id) =>
      withSession(Session(openSpaces: session.openSpaces, activeSpace: id));

  State showing(String id) {
    if (space(id) == null) {
      return this;
    }
    final open = session.openSpaces.contains(id)
        ? session.openSpaces
        : session.openSpaces.add(id);
    return withSession(Session(openSpaces: open, activeSpace: id));
  }

  State hiding(String id) {
    final open = session.openSpaces.removeWhere((s) => s == id);
    final active = session.activeSpace == id
        ? open.lastOrNull
        : session.activeSpace;
    return withSession(Session(openSpaces: open, activeSpace: active));
  }
}
