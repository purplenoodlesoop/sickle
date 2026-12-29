import "package:freezed_annotation/freezed_annotation.dart";

part "menu.freezed.dart";

enum MenuKind { tab, folder, split }

@freezed
abstract class MenuRequest with _$MenuRequest {
  const factory MenuRequest(MenuKind kind, String id, double x, double y) =
      _MenuRequest;
}
