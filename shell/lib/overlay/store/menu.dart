import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/overlay/model/menu.dart";
import "package:shell/overlay/store/generation.dart";

final menuOpened = Event<MenuRequest>();

final menuClosed = Event<void>();

final menuShortcuts = Store<IMap<String, ShortcutView>>.accum((ctx) {
  ctx.on(menuOpened).drop((_) async* {
    try {
      final views = await ctx.read(host).shortcuts();
      yield (_) => IMap({for (final view in views) view.action: view});
    } on Object catch (_) {
      return;
    }
  });
  return const IMapConst({});
});

final menu = Store<MenuRequest?>.accum((ctx) {
  ctx
    ..on(menuOpened).set((request) => request)
    ..on(menuClosed).queue((_) async* {
      if (ctx.current == null) {
        return;
      }
      final generation = ctx.read(overlayGeneration);
      yield (_) => null;
      try {
        await ctx.read(host).overlayDone(generation);
      } on Object catch (_) {
        return;
      }
    });
  return null;
});
