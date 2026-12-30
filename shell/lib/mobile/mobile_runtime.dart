import "dart:async";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/foundation.dart";
import "package:shell/core/core_session.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/store/standing.dart";
import "package:shell/update/store/updating.dart";
import "package:sickle_core/sickle_core.dart" as core;

class GeckoEngine implements core.Engine {
  const GeckoEngine(this.pages);

  final PageHost pages;

  @override
  Future<void> navigate(String tab, String url) => pages.navigate(tab, url);

  @override
  Future<void> recreate(String tab) => pages.recreate(tab);

  @override
  Future<void> reblock(String? tab) async {}
}

class MobileRuntime implements PageEvents {
  MobileRuntime(this.pages)
    : session = CoreSession(
        GeckoEngine(pages),
        phone: true,
        updates: Updating.known(phoneStanding, allowed: pages.allowInstalls),
      );

  final PageHost pages;
  final CoreSession session;
  final _spaces = StreamController<String>.broadcast(sync: true);
  IMap<String, core.PageFacts> _facts = const IMapConst({});
  IMap<String, String> _icons = const IMapConst({});
  core.IconCache? _iconCache;
  var _shown = (pages: const <PageSpec>[], tab: null as String?);
  StreamSubscription<core.State>? _following;
  StreamSubscription<Object?>? _closing;
  StreamSubscription<Object?>? _selecting;
  Future<bool> Function() onBack = () async => false;
  void Function(String url) onPeek = (_) {};
  void Function(String tab, String path) onSnapshot = (_, _) {};
  void Function(String tab) onPainted = (_) {};
  Future<PromptAnswer> Function(Prompt prompt) onPrompt = (_) async =>
      PromptAnswer(confirmed: false, chosen: []);
  ISet<String> _desktop = const ISetConst({});
  ISet<String> _insecure = const ISetConst({});
  void Function(({String tab, bool secure}) change) onSecure = (_) {};
  bool? _blocking;
  void Function(String url, String? sourceApp) onExternal = (_, _) {};
  void Function(String? link, String? image, String? title) onPressed =
      (_, _, _) {};
  void Function(String url, String title) onPeekMoved = (_, _) {};
  Timer? _ticking;
  var _started = false;
  var _attachedEarly = false;
  final _waitingLinks = <(String, String?)>[];

  static const minute = Duration(minutes: 1);

  Scope get scope => session.scope;

  core.State get state => session.state;

  Stream<String> get spaces => _spaces.stream;

  String? get activeSpace =>
      state.session.activeSpace ?? state.spaces.firstOrNull?.id;

  Future<void> start() async {
    session.start();
    scope.read(holds);
    PageEvents.setUp(this);
    final profile = await pages.profileDirectory();
    _iconCache = core.IconCache(Directory("$profile/../icons"));
    await session.open(profile, deviceName: await pages.deviceName());
    await pages.keepOnly(state.persisted.tabIds.toList());
    _knownIcons();
    _closing = scope.listen<({String id, DateTime at, ISet<String> live})>(
      core.tabClosed,
      (closed) {
        _visited = _visited.remove(closed.id);
        unawaited(_sync());
      },
    );
    _selecting = scope.listen<({String id, DateTime at})>(core.tabSelected, (
      _,
    ) {
      if (shownTab case final leaving?) {
        _visited = _visited.add(leaving);
      }
    });
    _following = scope.stream(core.world).listen((_) => unawaited(_sync()));
    _ticking = Timer.periodic(minute, (_) => unawaited(tick()));
    await _sync();
    await launched();
    _started = true;
    if (await pages.updatable()) {
      session.updater.follow();
    }
    for (final (url, sourceApp) in _waitingLinks) {
      onExternal(url, sourceApp);
    }
    _waitingLinks.clear();
    if (_attachedEarly) {
      _attachedEarly = false;
      attached();
    }
  }

  String? get shownTab {
    final space = activeSpace == null ? null : state.space(activeSpace!);
    final selected = space?.selected;
    if (selected == null) {
      return null;
    }
    return state.split(selected)?.focused ?? selected;
  }

  String? _lastSpace;

  ISet<String> _fetching = const ISetConst({});

  void _fetchMissingIcons() {
    final cache = _iconCache;
    if (cache == null) {
      return;
    }
    final wanted = {
      for (final tab in [
        ...state.favorites,
        for (final space in state.spaces) ...space.tabs,
      ])
        ?tab.iconUrl,
    };
    for (final url in wanted) {
      if (_icons.containsKey(url) || _fetching.contains(url)) {
        continue;
      }
      if (cache.pathOf(url) case final path?) {
        _icons = _icons.add(url, path);
        unawaited(_report());
        continue;
      }
      _fetching = _fetching.add(url);
      unawaited(
        cache.fetch([url]).then((fetched) async {
          final path = fetched == null ? null : cache.pathOf(fetched);
          if (path != null) {
            _icons = _icons.add(url, path);
            await _report();
          }
        }),
      );
    }
  }

  Future<void> _sync() async {
    _fetchMissingIcons();
    final blocking = !state.settings.blockingPaused;
    if (blocking != _blocking) {
      _blocking = blocking;
      await pages.blocking(blocking);
    }
    final active = activeSpace;
    final left = _lastSpace;
    _lastSpace = active;
    if (left != null &&
        left != active &&
        state.space(left)?.isPrivate == true) {
      await scope.fire(core.spaceRemoved, left).settled;
      return;
    }
    if (active != null) {
      _spaces.add(active);
    }
    final loaded = _open.toList()..sort();
    final next = (
      pages: [
        for (final id in loaded)
          if (state.tab(id) case final tab?)
            PageSpec(
              id: id,
              url: tab.url,
              private: state.spaceContaining(id)?.isPrivate ?? false,
            ),
      ],
      tab: shownTab,
    );
    if (next.tab == _shown.tab && listEquals(next.pages, _shown.pages)) {
      return;
    }
    _shown = next;
    final before = _facts.length;
    _facts = _facts.removeWhere((id, _) => !_open.contains(id));
    await pages.show(next.pages, next.tab);
    if (_facts.length != before) {
      await _report();
    }
  }

  ISet<String> _visited = const ISetConst({});

  ISet<String> get _open => {
    ...state.loaded,
    for (final id in _visited)
      if (state.tab(id) != null) id,
    ?shownTab,
  }.lock;

  Future<void> tick() async {
    final live = _open;
    _visited = const ISetConst({});
    await scope.fire(core.minuteTicked, (
      at: DateTime.now(),
      live: live,
      playing: _playing,
      holding: _typed,
      constrained: false,
      strain: core.noStrain,
    )).settled;
  }

  ISet<String> get _playing => {
    for (final MapEntry(:key, :value) in _facts.entries)
      if (value.audible) key,
  }.lock;

  ISet<String> get _typed => {
    for (final MapEntry(:key, :value) in _facts.entries)
      if (value.typed) key,
  }.lock;

  void hold(Hold by, {required bool on}) => scope.fire(held, (by: by, on: on));

  void _knownIcons() {
    final cache = _iconCache;
    if (cache == null) {
      return;
    }
    final tabs = [
      ...state.favorites,
      for (final space in state.spaces) ...space.tabs,
      for (final entry in state.archive) entry.tab,
    ];
    _icons = IMap.fromEntries([
      for (final url in tabs.map((t) => t.iconUrl).nonNulls)
        if (cache.pathOf(url) case final path?) MapEntry(url, path),
    ]);
    unawaited(_report());
  }

  @override
  void iconsFound(String tab, List<String> icons, String page) =>
      unawaited(_fetchIcon(tab, icons, page));

  Future<void> _fetchIcon(String tab, List<String> icons, String page) async {
    final cache = _iconCache;
    if (cache == null) {
      return;
    }
    final url = await cache.fetch(core.IconCache.candidates(icons, page));
    final path = url == null ? null : cache.pathOf(url);
    if (url == null || path == null) {
      return;
    }
    _icons = _icons.add(url, path);
    await scope.fire(core.iconFound, (id: tab, url: url)).settled;
    await _report();
  }

  Future<void> _report() => session.report(
    core.NativeFacts(
      pages: _facts,
      icons: _icons,
      playing: (_playing.toList()..sort()).lock,
      systemDark:
          PlatformDispatcher.instance.platformBrightness == Brightness.dark,
    ),
  );

  @override
  void navigated(String tab, String url, String title) =>
      scope.fire(core.tabNavigated, (id: tab, url: url, title: title));

  @override
  void titled(String tab, String title) =>
      scope.fire(core.tabTitled, (id: tab, title: title));

  @override
  void visited(String url, String title) => scope.fire(core.pageVisited, (
    url: url,
    title: title,
    at: DateTime.now(),
  ));

  bool desktopOn(String tab) => _desktop.contains(tab);

  @override
  Future<PromptAnswer> prompt(Prompt prompt) => onPrompt(prompt);

  @override
  Future<bool> allow(String tab, String host, String kind) async {
    final capture = core.CaptureKind.values.byName(kind);
    final known = state.settings.sites.captureAnswer(host: host, kind: capture);
    if (known != null) {
      return known;
    }
    final answer = await onPrompt(
      Prompt(
        tab: tab,
        host: host,
        kind: PromptKind.permission,
        choices: [],
        passwordOnly: false,
        value: kind,
      ),
    );
    await scope.fire(core.captureAnswered, (
      host: host,
      kind: capture,
      granted: answer.confirmed,
    )).settled;
    return answer.confirmed;
  }

  @override
  void changed(PageState page) {
    if (!_open.contains(page.id)) {
      return;
    }
    _desktop = page.desktop ? _desktop.add(page.id) : _desktop.remove(page.id);
    if (_insecure.contains(page.id) == page.secure) {
      _insecure = page.secure
          ? _insecure.remove(page.id)
          : _insecure.add(page.id);
      onSecure((tab: page.id, secure: page.secure));
    }
    _facts = _facts.add(
      page.id,
      core.PageFacts(
        loading: page.loading,
        audible: page.audible,
        mediaTitle: page.mediaTitle,
        canGoBack: page.canGoBack,
        canGoForward: page.canGoForward,
        typed: page.typed,
        capturing: page.capturing,
      ),
    );
    unawaited(_report());
  }

  @override
  void opened(String tab, String url, String from) =>
      scope.fire(core.tabOpened, (
        tab: core.Tab.opened(id: tab, url: url, at: DateTime.now()),
        space: state.spaceContaining(from)?.id ?? activeSpace ?? "",
        select: true,
      ));

  @override
  void closed(String tab) => scope.fire(core.tabClosed, (
    id: tab,
    at: DateTime.now(),
    live: state.loaded,
  ));

  @override
  Future<bool> back() => onBack();

  @override
  Future<bool> linked(String tab, String url, String from) async {
    if (!state.peeks(tab, url, from: from)) {
      return false;
    }
    onPeek(url);
    return true;
  }

  @override
  void peeked(String url, String title) => onPeekMoved(url, title);

  /// A link from another app. One that arrives while the profile is still
  /// loading waits for it, since there is no Space to open it in yet.
  @override
  void external(String url, String? sourceApp) => _started
      ? onExternal(url, sourceApp)
      : _waitingLinks.add((url, sourceApp));

  /// A new activity took over this engine with an empty page view: everything
  /// shown before is sent again, and the link it was opened with is opened.
  @override
  void attached() {
    if (!_started) {
      _attachedEarly = true;
      return;
    }
    _shown = (pages: const <PageSpec>[], tab: null);
    _blocking = null;
    _facts = const IMapConst({});
    hold(Hold.elsewhere, on: false);
    unawaited(_sync().then((_) => launched()));
  }

  @override
  void elsewhere(bool waits) => hold(Hold.elsewhere, on: waits);

  @override
  void snapshot(String tab, String path) => onSnapshot(tab, path);

  @override
  void painted(String tab) => onPainted(tab);

  @override
  void pressed(String tab, String? link, String? image, String? title) =>
      onPressed(link, image, title);

  Future<void> launched() async {
    final launch = await pages.takeLaunch();
    if (launch != null) {
      onExternal(launch.url, launch.sourceApp);
    }
  }

  Future<void> stop() async {
    _ticking?.cancel();
    await _following?.cancel();
    await _closing?.cancel();
    await _selecting?.cancel();
    PageEvents.setUp(null);
    await session.flush();
    await session.stop();
  }
}
