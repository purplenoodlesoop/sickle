import "dart:ui";

import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";

part "flight.freezed.dart";

@freezed
abstract class Flight with _$Flight {
  const factory Flight({
    required TabView tab,
    required Rect from,
    required Rect to,
    required TierKind fromTier,
    required TierKind toTier,
  }) = _Flight;
}
