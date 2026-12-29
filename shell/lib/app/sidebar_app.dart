import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/field_guard.dart";
import "package:shell/app/navigator.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/client.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/development/snapshot_channel.dart";
import "package:shell/sidebar/widget/sidebar_shell.dart";
import "package:shell/sidebar/widget/space_carousel.dart";

class SidebarApp extends StatefulWidget {
  const SidebarApp({required this.view, required this.core, super.key});

  final int view;
  final CorePort core;

  @override
  State<SidebarApp> createState() => _SidebarAppState();
}

class _SidebarAppState extends State<SidebarApp> {
  late final _suffix = "${widget.view}";
  late final _scope = Scope(
    overrides: {
      host.overrideWith(
        Store<SidebarHost>.accum(
          (_) => SidebarHost(messageChannelSuffix: _suffix),
        ),
      ),
      corePort.overrideWith(Store<CorePort>.accum((_) => widget.core)),
    },
  );
  late final _client = SidebarClientImpl(_scope);

  @override
  void initState() {
    super.initState();
    _scope.read(viewFeed);
    _client.install(_suffix);
    DevelopmentSnapshotChannel(_scope, view: widget.view).install();
  }

  @override
  void dispose() {
    _client.uninstall(_suffix);
    DevelopmentSnapshotChannel(_scope, view: widget.view).uninstall();
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Caffeine(scopeFactory: (_) => _scope, child: const ThemedApp());
}

class ThemedApp extends StatelessWidget {
  const ThemedApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: context.state(navigatorKey, listen: false),
    debugShowCheckedModeBanner: false,
    themeAnimationDuration: SpaceCarousel.duration,
    themeAnimationCurve: Curves.easeOutCubic,
    theme: sidebarTheme(Palette.of(context.state(paletteSeed))),
    home: const FieldGuard(child: RepaintBoundary(child: SidebarShell())),
  );
}
