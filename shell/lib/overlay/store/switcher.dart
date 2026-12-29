import "dart:typed_data";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/overlay/model/switcher.dart";
import "package:shell/overlay/store/generation.dart";

final switcherStepped = Event<int>();

final switcherCommitted = Event<void>();

final switcherCancelled = Event<void>();

final switcherClosed = Event<void>();

const switcherShown = 8;

final switcher = Store<Switcher>.accum((ctx) {
  ctx
    ..on(switcherStepped).parallel((step) async* {
      final current = ctx.current;
      if (current.open) {
        yield (_) => current.stepped(step);
        return;
      }
      final opened = Switcher.opened(ctx.read(allTabs), step);
      yield (_) => opened;
      for (final tab in opened.tabs.take(switcherShown).where((t) => t.live)) {
        ctx.fire(previewAsked, tab.id);
      }
    })
    ..on(switcherCommitted).queue((_) async* {
      if (!ctx.current.open) {
        return;
      }
      final chosen = ctx.current.chosen;
      final generation = ctx.read(overlayGeneration);
      yield (_) => Switcher.closed;
      final api = ctx.read(host);
      if (chosen != null) {
        await api.selectTab(chosen.id);
      }
      await api.overlayDone(generation);
    })
    ..on(switcherCancelled).set((_) => Switcher.closed)
    ..on(switcherClosed).queue((_) async* {
      final current = ctx.current;
      final chosen = current.chosen;
      if (!current.open || chosen == null) {
        return;
      }
      yield (_) => current.without(chosen.id);
      await ctx.read(host).closeTab(chosen.id);
    });
  return Switcher.closed;
});

final switcherOpen = switcher.select((s) => s.open);

final previewAsked = Event<String>();

final previews = Store<IMap<String, Uint8List>>.accum((ctx) {
  ctx
    ..on(previewAsked).parallel((id) async* {
      if (ctx.current.containsKey(id)) {
        return;
      }
      try {
        final png = await ctx.read(host).preview(id);
        if (png != null) {
          yield (now) => now.add(id, png);
        }
      } on Object catch (_) {
        return;
      }
    })
    ..on(switcherCancelled).set((_) => const IMapConst({}))
    ..on(switcherCommitted).set((_) => const IMapConst({}));
  return const IMapConst({});
});
