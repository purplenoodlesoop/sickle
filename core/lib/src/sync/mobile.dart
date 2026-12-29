import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/state.dart";

extension Mobilising on State {
  static const name = "Mobile";

  State mobilised({required String newId}) {
    final found = spaces
        .where((s) => s.name == name && !s.isPrivate && !s.archived)
        .firstOrNull;
    final mobile = found ?? Space(id: newId, name: name, icon: "phone");
    final all = found == null ? spaces.insert(0, mobile) : spaces;
    return copyWith(
      spaces: all,
      session: session.copyWith(
        openSpaces: session.openSpaces.contains(mobile.id)
            ? session.openSpaces
            : IList([mobile.id, ...session.openSpaces]),
        activeSpace: mobile.id,
      ),
    );
  }
}
