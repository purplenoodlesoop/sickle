import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/state.dart";

extension Peeking on State {
  bool peeks(String tab, String url, {String? from}) {
    final tier = tierOf(tab);
    if (tier == null) {
      return false;
    }
    final active = session.activeSpace;
    final space =
        spaceContaining(tab) ?? (active == null ? null : this.space(active));
    final scope = space?.peek ?? PeekScope.pinned;
    if (scope == PeekScope.off || space?.isPrivate == true) {
      return false;
    }
    if (Uri.tryParse(url)?.host == Uri.tryParse(from ?? "")?.host) {
      return false;
    }
    return tier != Tier.today || scope == PeekScope.all;
  }
}
