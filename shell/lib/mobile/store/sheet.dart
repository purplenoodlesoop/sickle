import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/mobile/store/link_menu.dart";
import "package:shell/mobile/store/peek.dart";
import "package:shell/mobile/store/prompts.dart";
import "package:shell/overlay/store/menu.dart";

final sheetOpened = Event<void>();

final sheetClosed = Event<void>();

final sheetDragged = Event<double>();

final sheetReleased = Event<double>();

final sheetOpen = Store<bool>.accum((ctx) {
  ctx
    ..on(sheetOpened).set((_) => true)
    ..on(sheetClosed).set((_) => false)
    ..on(selectPressed).set((_) => false);
  return false;
});

final sheetMoving = Store<bool>.accum((ctx) {
  ctx
    ..on(sheetDragged).set((_) => true)
    ..on(sheetReleased).set((_) => false);
  return false;
});

final covered = Store<bool>.derive(
  (s) =>
      sheetOpen(s) ||
      sheetMoving(s) ||
      menu(s) != null ||
      commandBarOpen(s) ||
      peek(s) != null ||
      linkMenu(s) != null ||
      prompts(s).isNotEmpty,
);
