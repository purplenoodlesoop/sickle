import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/browser/engine.dart";
import "package:sickle_core/src/browser/organising.dart";
import "package:sickle_core/src/browser/space_events.dart";
import "package:sickle_core/src/browser/tab_events.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/settings/settings.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/archive_changes.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/settings_changes.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/tab.dart";

final spaces = Store<IList<Space>>.accum((ctx) {
  ctx.organise((s) => s.spaces);
  return const IListConst([]);
});

final favorites = Store<IList<Tab>>.accum((ctx) {
  ctx.organise((s) => s.favorites);
  return const IListConst([]);
});

final archive = Store<IList<ArchivedTab>>.accum((ctx) {
  ctx.organise((s) => s.archive);
  return const IListConst([]);
});

final session = Store<Session>.accum((ctx) {
  ctx.organise((s) => s.session);
  return Session.empty;
});

final loadedPages = Store<ISet<String>>.accum((ctx) {
  ctx.organise((s) => s.loaded);
  return const ISetConst({});
});

final engineCommands = Store<int>.accum((ctx) {
  Stream<Edit<int>> sent(
    Future<void> Function(Engine engine, State before) send,
  ) async* {
    await send(ctx.read(engine), ctx.read(world));
    yield (now) => now + 1;
  }

  ctx
    ..on(homeReset).queue(
      (id) => sent((engine, before) async {
        final home = before.tab(id)?.home;
        if (home != null) {
          await engine.navigate(id, home);
        }
      }),
    )
    ..on(autoplaySet).queue(
      (e) => sent((engine, before) async {
        for (final tab in before.tabsOn(e.host)) {
          await engine.recreate(tab);
        }
      }),
    )
    ..on(blockingSet).queue(
      (e) => sent((engine, before) async {
        for (final tab in before.tabsOn(e.host)) {
          await engine.reblock(tab);
        }
      }),
    )
    ..on(
      blockingPausedSet,
    ).queue((_) => sent((engine, _) => engine.reblock(null)))
    ..on(minuteTicked).queue(
      (e) => sent((engine, before) async {
        final busy = e.playing.addAll(e.holding);
        for (final tab in before.outgrown(busy, e.strain)) {
          await engine.recreate(tab);
        }
      }),
    );
  return 0;
});

final settings = Store<Settings>.accum((ctx) {
  void set<E>(Event<E> event, Settings Function(Settings, E) change) =>
      ctx.on(event).set((value) => change(ctx.current, value));
  set(stateLoaded, (_, loaded) => loaded.settings);
  set(settingsReplaced, (_, next) => next);
  set(externalLinksSet, (s, target) => s.withExternalLinks(target));
  set(rulesWithinSpaceSet, (s, on) => s.withRulesWithinSpace(enabled: on));
  set(autoplaySet, (s, e) => s.allowingAutoplay(e.host, allowed: e.allowed));
  set(
    pictureInPictureSet,
    (s, e) => s.pictureInPicture(e.host, enabled: e.enabled),
  );
  set(blockingPausedSet, (s, paused) => s.pausingBlocking(paused: paused));
  set(blockingSet, (s, e) => s.blocking(e.host, enabled: e.enabled));
  set(
    captureAnswered,
    (s, e) => s.withSites(
      s.sites.answering(host: e.host, kind: e.kind, granted: e.granted),
    ),
  );
  set(
    captureForgotten,
    (s, e) => s.withSites(s.sites.forgetting(host: e.host, kind: e.kind)),
  );
  set(
    appLinkAllowed,
    (s, e) =>
        s.withSites(s.sites.allowingAppLink(host: e.host, scheme: e.scheme)),
  );
  set(zoomSet, (s, e) => s.withSites(s.sites.zooming(e.host, e.level)));
  return Settings.standard;
});

final history = Store<IList<HistoryEntry>>.accum((ctx) {
  ctx
    ..on(stateLoaded).set((loaded) => loaded.history)
    ..on(stateSynced).set((synced) => synced.history)
    ..on(pageVisited).set(
      (e) => ctx.current.visiting(
        e.url,
        title: e.title,
        at: e.at,
        limit: ctx.read(settings).historyLimit,
      ),
    )
    ..on(historyCleared).set((_) => const IListConst([]));
  return const IListConst([]);
});

final shortcuts = Store<IMap<String, KeyCombo>>.accum((ctx) {
  ctx
    ..on(stateLoaded).set((loaded) => loaded.shortcuts)
    ..on(shortcutBound).set(
      (e) => State.empty
          .withShortcuts(ctx.current)
          .binding(e.action, e.combo)
          .shortcuts,
    );
  return const IMapConst({});
});

final rules = Store<IList<Rule>>.accum((ctx) {
  ctx
    ..on(stateLoaded).set((loaded) => loaded.rules)
    ..on(stateSynced).set((synced) => synced.rules)
    ..on(ruleSaved).set((rule) => ctx.current.saving(rule))
    ..on(
      ruleDeleted,
    ).set((id) => ctx.current.removeWhere((rule) => rule.id == id))
    ..on(ruleMoved).set((e) => ctx.current.moving(e.id, to: e.to));
  return const IListConst([]);
});

final world = Store<State>.derive(
  (s) => State(
    spaces: spaces(s),
    favorites: favorites(s),
    archive: archive(s),
    settings: settings(s),
    session: session(s),
    shortcuts: shortcuts(s),
    rules: rules(s),
    history: history(s),
    loaded: loadedPages(s),
  ),
);

final shownTabs = world.select((s) => s.shownTabs);
