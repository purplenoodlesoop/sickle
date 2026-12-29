import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/store/hover.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class DevBadge extends StatelessWidget {
  const DevBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 4),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: context.palette.accent.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      "DEV",
      style: TextStyle(
        fontSize: 9,
        color: context.palette.text,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class HomeButton extends StatelessWidget {
  const HomeButton({required this.tab, super.key});

  final TabView tab;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: "Return home",
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => context.state(host, listen: false).resetHome(tab.id),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(Icons.undo, size: 13, color: context.palette.muted),
      ),
    ),
  );
}

enum TrailingAction { archive, unload, unpin }

extension TrailingActionOf on TabView {
  TrailingAction? trailing(TierKind tier) => switch (tier) {
    TierKind.today => TrailingAction.archive,
    TierKind.pinned when live => TrailingAction.unload,
    TierKind.pinned => TrailingAction.unpin,
    TierKind.favorites => null,
  };
}

class LoadingRing extends StatelessWidget {
  const LoadingRing({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 20,
    height: 20,
    child: Stack(
      alignment: Alignment.center,
      children: [
        child,
        AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: active ? 1 : 0,
          child: active
              ? CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: context.palette.accent,
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

class TrailingButton extends StatelessWidget {
  const TrailingButton({required this.tab, required this.tier, super.key});

  final TabView tab;
  final TierKind tier;

  @override
  Widget build(BuildContext context) {
    final action = tab.trailing(tier);
    final hovered = Device.phone || context.state(hoveredTabId) == tab.id;
    if (action == null) {
      return const SizedBox(width: 22);
    }
    final api = context.state(host, listen: false);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 70),
      opacity: hovered ? 1 : 0,
      child: IgnorePointer(
        ignoring: !hovered,
        child: Tooltip(
          message: switch (action) {
            TrailingAction.archive => "Archive",
            TrailingAction.unload => "Unload",
            TrailingAction.unpin => "Unpin",
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              switch (action) {
                case TrailingAction.archive:
                  Caffeine.of(context).fire(closePressed, tab.id);
                  unawaited(api.closeTab(tab.id));
                case TrailingAction.unload:
                  unawaited(api.closeTab(tab.id));
                case TrailingAction.unpin:
                  unawaited(api.unpinTab(tab.id));
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                action == TrailingAction.unload ? Icons.remove : Icons.close,
                size: 14,
                color: context.palette.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DragFeedback extends StatelessWidget {
  const DragFeedback({required this.tab, super.key});

  final TabView tab;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TabIcon(tab: tab),
          const SizedBox(width: 8),
          Text(
            tab.title,
            style: TextStyle(fontSize: 13, color: context.palette.text),
          ),
        ],
      ),
    ),
  );
}
