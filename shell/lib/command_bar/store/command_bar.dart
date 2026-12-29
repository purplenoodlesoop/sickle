import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/trace.dart";
import "package:shell/command_bar/model/command_bar.dart";
import "package:shell/command_bar/store/suggester.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/overlay/store/generation.dart";
import "package:sickle_core/sickle_core.dart" as core;
import "package:sickle_core/sickle_core.dart" show SearchEntries, Searching;

final commandBarOpened = Event<({String? query, bool standalone})>();

final commandBarClosed = Event<void>();

final queryTyped = Event<String>();

final searchRequested = Event<void>();

final resultMoved = Event<int>();

final preconnectWanted = Event<void>();

final resultRun = Event<void>();

final commandBar = Store<CommandBar>.accum((ctx) {
  ctx.read(windowSpace);

  SearchEntries index() {
    final space = ctx.read(windowSpace);
    final state = space == null ? core.State.empty : ctx.read(corePort).state;
    return SearchEntries.of(state.searchIndex(space ?? ""));
  }

  Future<void> done(int generation) async {
    try {
      await ctx.read(host).overlayDone(generation);
    } on Object catch (_) {
      return;
    }
  }

  ctx
    ..on(commandBarOpened).restart((opened) async* {
      yield (now) =>
          now.openedWith(opened.query, standalone: opened.standalone);
      final loaded = index();
      ctx.trace("index loaded: ${loaded.history.length} history");
      yield (now) => now.indexed(loaded);
      ctx.fire(searchRequested, null);
    })
    ..on(commandBarClosed).parallel((_) async* {
      if (!ctx.current.open) {
        return;
      }
      final generation = ctx.read(overlayGeneration);
      yield (now) => now.closedKeepingGeneration;
      await done(generation);
    })
    ..on(queryTyped).parallel((text) async* {
      yield (now) => now.typed(text);
      ctx.fire(searchRequested, null);
    })
    ..on(searchRequested).restart((_) async* {
      final query = ctx.current.query.trim();
      yield (now) => now.searched;
      if (query.isEmpty) {
        return;
      }
      final suggested = await ctx.read(suggester).suggest(query);
      if (ctx.current.open && ctx.current.query.trim() == query) {
        yield (now) => now.suggested(suggested);
        ctx.fire(preconnectWanted, null);
      }
    })
    ..on(resultMoved).parallel((by) async* {
      yield (now) => now.moved(by);
      ctx.fire(preconnectWanted, null);
    })
    ..on(preconnectWanted).restart((_) async* {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final bar = ctx.current;
      final chosen = bar.chosen;
      if (!bar.open || chosen == null) {
        return;
      }
      try {
        await ctx.read(host).preconnect(chosen.id, bar.query.trim());
      } on Object catch (_) {
        return;
      }
    })
    ..on(resultRun).queue((_) async* {
      final bar = ctx.current;
      if (!bar.open) {
        return;
      }
      final generation = ctx.read(overlayGeneration);
      final chosen = bar.chosen;
      yield (_) => bar.closedKeepingGeneration;
      if (chosen != null) {
        await ctx.read(host).run(chosen.id, bar.query);
      } else if (bar.query.trim().isNotEmpty) {
        await ctx.read(host).openUrl(bar.query.trim(), true);
      }
      await done(generation);
    });
  return CommandBar.closed;
});

final commandBarOpen = commandBar.select((b) => b.open);

final commandBarStandalone = commandBar.select((b) => b.open && b.standalone);
