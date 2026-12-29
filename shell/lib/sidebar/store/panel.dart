import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/model/panel.dart";

final panelToggled = Event<Panel>();

final panelClosed = Event<void>();

final panel = Store<Panel>.accum((ctx) {
  Future<void> tell(Panel shown) async {
    try {
      await ctx
          .read(host)
          .panelShown(shown != Panel.none, shown == Panel.settings);
    } on Object catch (_) {
      return;
    }
  }

  ctx
    ..on(panelToggled).parallel((asked) async* {
      final next = ctx.current == asked ? Panel.none : asked;
      yield (_) => next;
      await tell(next);
    })
    ..on(panelClosed).parallel((_) async* {
      if (ctx.current == Panel.none) {
        return;
      }
      yield (_) => Panel.none;
      await tell(Panel.none);
    });
  return Panel.none;
});
