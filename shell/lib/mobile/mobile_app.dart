import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/mobile/mobile_host.dart";
import "package:shell/mobile/mobile_runtime.dart";
import "package:shell/mobile/store/find.dart";
import "package:shell/mobile/store/link_menu.dart";
import "package:shell/mobile/store/peek.dart";
import "package:shell/mobile/store/prompts.dart";
import "package:shell/mobile/store/security.dart";
import "package:shell/mobile/store/sheet.dart";
import "package:shell/mobile/store/snapshots.dart";
import "package:shell/mobile/store/standing.dart";
import "package:shell/mobile/widget/empty_space.dart";
import "package:shell/mobile/widget/link_sheet.dart";
import "package:shell/mobile/widget/mobile_sheet.dart";
import "package:shell/mobile/widget/peek_layer.dart";
import "package:shell/mobile/widget/prompt_layer.dart";
import "package:shell/mobile/widget/sheet_layer.dart";
import "package:shell/mobile/widget/swipe_deck.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/settings/store/sync.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";

class MobileApp extends StatefulWidget {
  const MobileApp({required this.runtime, super.key});

  final MobileRuntime runtime;

  @override
  State<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends State<MobileApp> {
  late final _host = MobileHost(widget.runtime, _ui);

  Scope _ui() => _scope;

  late final _scope = Scope(
    overrides: {
      host.overrideWith(Store<SidebarHost>.accum((_) => _host)),
      mobileHost.overrideWith(Store<MobileHost>.accum((_) => _host)),
      codeScanner.overrideWith(
        Store<Future<String?> Function()?>.accum(
          (_) => widget.runtime.pages.scanCode,
        ),
      ),
      corePort.overrideWith(
        Store<CorePort>.accum((_) => widget.runtime.session),
      ),
    },
  );
  late final List<StreamSubscription<Object?>> _following;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _scope
      ..read(viewFeed)
      ..read(menu)
      ..read(commandBar)
      ..read(sheetOpen)
      ..read(peek)
      ..read(linkMenu)
      ..read(snapshots);
    _following = [
      widget.runtime.spaces.distinct().listen(
        (id) => _scope.fire(windowShown, id),
      ),
      _scope
          .stream(covered)
          .distinct()
          .listen((full) => unawaited(widget.runtime.pages.cover(full))),
      _scope
          .stream(peek)
          .listen((shown) => widget.runtime.hold(Hold.peek, on: shown != null)),
      _scope
          .stream(prompts)
          .listen(
            (asked) => widget.runtime.hold(Hold.prompt, on: asked.isNotEmpty),
          ),
    ];
    widget.runtime
      ..onBack = _back
      ..onPrompt = _scope.ask
      ..onSecure = ((change) => _scope.fire(pageSecured, change))
      ..onPeek = ((url) => _scope.fire(peekOpened, url))
      ..onPainted = ((tab) => _scope.fire(pagePainted, tab))
      ..onSnapshot = ((tab, path) {
        _scope.fire(snapshotTaken, (tab: tab, path: path));
      })
      ..onExternal = ((url, source) => unawaited(_external(url, source)))
      ..onPressed = ((link, image, title) {
        unawaited(HapticFeedback.mediumImpact());
        _scope.fire(
          linkPressed,
          PressedLink(link: link, image: image, title: title),
        );
      })
      ..onPeekMoved = ((url, title) =>
          _scope.fire(peekMoved, (url: url, title: title)));
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(widget.runtime.session.flush()),
    );
  }

  Future<void> _external(String url, String? source) async {
    await _scope.fire(sheetClosed, null).settled;
    await _scope.fire(peekClosed, null).settled;
    await _host.openRouted(url, sourceApp: source, follow: true);
  }

  Future<bool> _back() async {
    if (_scope.read(prompts).isNotEmpty) {
      await _scope.answer(confirmed: false);
      return true;
    }
    if (_scope.read(finding)) {
      await _scope.fire(findClosed, null).settled;
      return true;
    }
    if (_scope.read(linkMenu) != null) {
      await _scope.fire(linkMenuClosed, null).settled;
      return true;
    }
    if (_scope.read(peek) != null) {
      await _scope.fire(peekClosed, null).settled;
      return true;
    }
    if (_scope.read(commandBarOpen)) {
      await _scope.fire(commandBarClosed, null).settled;
      return true;
    }
    if (_scope.read(menu) != null) {
      await _scope.fire(menuClosed, null).settled;
      return true;
    }
    if (_scope.read(sheetOpen) && _scope.read(panel) != Panel.none) {
      await _scope.fire(panelClosed, null).settled;
      return true;
    }
    if (_scope.read(sheetOpen)) {
      await _scope.fire(sheetClosed, null).settled;
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final watch in _following) {
      unawaited(watch.cancel());
    }
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Caffeine(scopeFactory: (_) => _scope, child: const _ThemedApp());
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    color: Colors.transparent,
    theme: sidebarTheme(Palette.of(context.state(paletteSeed))),
    home: const Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          EmptySpace(),
          SwipeDeck(),
          PeekLayer(),
          MobileSheet(),
          MenuSheet(),
          CommandLayer(),
          LinkSheet(),
          PromptLayer(),
        ],
      ),
    ),
  );
}
