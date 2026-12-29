import "package:caffeine/caffeine.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "link_menu.freezed.dart";

@freezed
abstract class PressedLink with _$PressedLink {
  const factory PressedLink({String? link, String? image, String? title}) =
      _PressedLink;
}

final linkPressed = Event<PressedLink>();

final linkMenuClosed = Event<void>();

final linkMenu = Store<PressedLink?>.accum((ctx) {
  ctx
    ..on(linkPressed).set((pressed) => pressed)
    ..on(linkMenuClosed).set((_) => null);
  return null;
});
