import "package:freezed_annotation/freezed_annotation.dart";

part "hover.freezed.dart";

@freezed
abstract class Hover with _$Hover {
  const factory Hover(String tabId, double top) = _Hover;
}
