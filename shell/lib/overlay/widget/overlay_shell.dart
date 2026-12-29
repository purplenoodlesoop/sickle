import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/command_bar/widget/command_bar_panel.dart";
import "package:shell/overlay/store/generation.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/overlay/store/switcher.dart";
import "package:shell/overlay/widget/menu_panel.dart";
import "package:shell/overlay/widget/preview_card.dart";
import "package:shell/overlay/widget/switcher_panel.dart";

class OverlayShell extends StatelessWidget {
  const OverlayShell({super.key});

  @override
  Widget build(BuildContext context) {
    final barOpen = context.state(commandBarOpen);
    final standalone = context.state(commandBarStandalone);
    final switching = context.state(switcherOpen);
    context.state(reveals);
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _dismiss(Caffeine.of(context)),
          child: _Dim(
            shown: (barOpen && !standalone) || switching,
            child: switch ((barOpen, switching)) {
              (true, _) => const Entering(
                key: ValueKey("bar"),
                child: CommandBarPanel(),
              ),
              (false, true) => const Entering(
                key: ValueKey("switcher"),
                child: SwitcherPanel(),
              ),
              (false, false) => const SizedBox.expand(),
            },
          ),
        ),
        const PreviewLayer(),
        const MenuLayer(),
        const KeepsRasterizing(),
      ],
    );
  }

  void _dismiss(Scope scope) {
    commandBarClosed(scope);
    switcherCancelled(scope);
    menuClosed(scope);
  }
}

/// The dim behind the Command Bar and the switcher fades in with the panel and
/// leaves at once, so a closed overlay never lingers.
class _Dim extends StatelessWidget {
  const _Dim({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => shown
      ? TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Entering.duration,
          curve: Curves.easeOutCubic,
          child: child,
          builder: (context, t, child) => ColoredBox(
            color: Colors.black.withValues(alpha: 0.38 * t),
            child: child,
          ),
        )
      : child;
}

class KeepsRasterizing extends StatelessWidget {
  const KeepsRasterizing({super.key});

  @override
  Widget build(BuildContext context) => const Positioned(
    left: 0,
    top: 0,
    width: 1,
    height: 1,
    child: IgnorePointer(child: ColoredBox(color: Color(0x01000000))),
  );
}

class Entering extends StatelessWidget {
  const Entering({required this.child, super.key});

  final Widget child;

  static const duration = Duration(milliseconds: 120);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duration,
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.scale(scale: 0.97 + 0.03 * t, child: child),
    ),
  );
}
