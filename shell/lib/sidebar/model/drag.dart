import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";

part "drag.freezed.dart";

@freezed
sealed class Dragged with _$Dragged {
  const factory Dragged.tab(String id) = DraggedTab;
  const factory Dragged.folder(String id) = DraggedFolder;
}

@freezed
abstract class DropSpot with _$DropSpot {
  const DropSpot._();

  const factory DropSpot({
    required TierKind tier,
    required int index,
    String? folderId,
  }) = _DropSpot;

  static const favorites = DropSpot(tier: TierKind.favorites, index: 0);
}
