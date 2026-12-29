import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";

final boostsAsked = Event<void>();

final boostSaved = Event<BoostView>();

final boostDeleted = Event<String>();

final boostEdited = Event<BoostView?>();

final boostCreated = Event<void>();

final boostImported = Event<String>();

final editingBoost = Store<BoostView?>.accum((ctx) {
  ctx
    ..on(boostEdited).set((boost) => boost)
    ..on(boostDeleted).set((_) => null)
    ..on(boostCreated).drop((_) async* {
      final awaited = await ctx.read(host).newBoostForCurrentSite();
      yield (_) => awaited;
    });
  return null;
});

final boosts = Store<IList<BoostView>>.accum((ctx) {
  Future<IList<BoostView>> load() async {
    try {
      return (await ctx.read(host).boosts()).toIList();
    } on Object catch (_) {
      return const IListConst([]);
    }
  }

  ctx
    ..on(boostsAsked).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(selectedUrl).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(boostSaved).queue((boost) async* {
      await ctx.read(host).saveBoost(boost);
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(boostDeleted).queue((id) async* {
      await ctx.read(host).deleteBoost(id);
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(boostImported).queue((url) async* {
      await ctx.read(host).importBoost(url);
      final awaited = await load();
      yield (_) => awaited;
    });
  boostsAsked(ctx);
  return const IListConst([]);
});
