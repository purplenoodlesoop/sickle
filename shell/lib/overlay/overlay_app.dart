import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/field_guard.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/development/snapshot_channel.dart";
import "package:shell/overlay/overlay_client.dart";
import "package:shell/overlay/widget/overlay_shell.dart";
import "package:shell/sidebar/widget/space_carousel.dart";

class OverlayApp extends StatefulWidget {
  const OverlayApp({required this.view, required this.core, super.key});

  final int view;
  final CorePort core;

  @override
  State<OverlayApp> createState() => _OverlayAppState();
}

class _OverlayAppState extends State<OverlayApp> {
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
  late final _client = OverlayClientImpl(_scope);
  late final _snapshots = DevelopmentSnapshotChannel(
    _scope,
    view: widget.view,
    commandBar: true,
  );

  @override
  void initState() {
    super.initState();
    _scope.read(viewFeed);
    _client.install(_suffix);
    _snapshots.install();
  }

  @override
  void dispose() {
    _client.uninstall(_suffix);
    _snapshots.uninstall();
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Caffeine(scopeFactory: (_) => _scope, child: const _ThemedOverlay());
}

class _ThemedOverlay extends StatelessWidget {
  const _ThemedOverlay();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    themeAnimationDuration: SpaceCarousel.duration,
    themeAnimationCurve: Curves.easeOutCubic,
    color: Colors.transparent,
    theme: sidebarTheme(Palette.of(context.state(paletteSeed))),
    home: const FieldGuard(child: RepaintBoundary(child: OverlayShell())),
  );
}
