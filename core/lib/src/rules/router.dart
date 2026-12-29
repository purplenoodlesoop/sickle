import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/state.dart";

part "router.freezed.dart";

@freezed
abstract class Routed with _$Routed {
  const factory Routed({
    required String space,
    required Tier tier,
    required bool littleWindow,
    required bool byRule,
    String? folder,
  }) = _Routed;
}

extension Router on State {
  Routed? route(
    String url, {
    required String? sourceApp,
    required String? from,
    required bool allowLittle,
  }) {
    final rule = rules.route(url, sourceApp: sourceApp);
    final target = rule == null ? null : space(rule.target.space);
    if (rule != null && target != null && !target.archived) {
      return Routed(
        space: rule.target.space,
        tier: rule.target.tier,
        folder: rule.target.folder,
        littleWindow: rule.target.littleWindow && allowLittle,
        byRule: true,
      );
    }
    final fallback = from ?? session.activeSpace ?? liveSpaces.firstOrNull?.id;
    return fallback == null
        ? null
        : Routed(
            space: fallback,
            tier: Tier.today,
            littleWindow: false,
            byRule: false,
          );
  }
}
