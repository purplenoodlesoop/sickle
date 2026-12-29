import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/model/hover.dart";
import "package:shell/sidebar/store/drag.dart";
import "package:shell/sidebar/store/hover.dart";
import "package:shell/sidebar/store/rename.dart";
import "package:shell/sidebar/widget/equaliser.dart";
import "package:shell/sidebar/widget/flight_layer.dart";
import "package:shell/sidebar/widget/live_dot.dart";
import "package:shell/sidebar/widget/press_target.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/sidebar/widget/rename_field.dart";
import "package:shell/sidebar/widget/row_geometry.dart";
import "package:shell/sidebar/widget/selection_pill.dart";
import "package:shell/sidebar/widget/swipe_to_close.dart";
import "package:shell/sidebar/widget/tab_icon.dart";
import "package:shell/sidebar/widget/tab_row_parts.dart";
import "package:shell/sidebar/widget/tiers_list.dart";

const rowHeight = 32.0;

class TabRow extends StatelessWidget {
  const TabRow({
    required this.tab,
    required this.tier,
    super.key,
    this.depth = 0,
    this.highlighted,
  });

  final TabView tab;
  final TierKind tier;
  final int depth;
  final bool? highlighted;

  @override
  Widget build(BuildContext context) {
    final editing = context.state(renaming) == tab.id;
    final selected = highlighted ?? (context.state(selectedId) == tab.id);
    final api = context.state(host, listen: false);
    final row = _Row(
      handle: Device.phone && !editing
          ? LongPressDraggable<Dragged>(
              delay: Duration.zero,
              hapticFeedbackOnStart: false,
              data: Dragged.tab(tab.id),
              onDragStarted: () {
                unawaited(HapticFeedback.mediumImpact());
                Caffeine.of(context).fire(dragStarted, null);
              },
              onDragEnd: (_) => Caffeine.of(context).fire(dragEnded, null),
              dragAnchorStrategy: pointerDragAnchorStrategy,
              feedback: DragFeedback(tab: tab),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.drag_indicator,
                  size: 18,
                  color: context.palette.muted,
                ),
              ),
            )
          : null,
      tab: tab,
      tier: tier,
      editing: editing,
      selected: selected,
      onPressed: editing
          ? null
          : () {
              context.scopeOf
                ..fire(selectPressed, tab.id)
                ..pressed(tab.id);
              unawaited(api.selectTab(tab.id));
            },
      onReleased: editing ? null : () => context.scopeOf.released(tab.id),
    );
    if (editing) {
      return Padding(
        padding: EdgeInsets.only(left: 16.0 * depth),
        child: row,
      );
    }
    final action = tab.trailing(tier);
    return RowAnchor(
      id: tab.id,
      tier: tier,
      child: _Swiped(
        enabled: Device.phone && action != null,
        onClose: () {
          context.scopeOf.fire(closePressed, tab.id);
          unawaited(
            action == TrailingAction.unpin
                ? api.unpinTab(tab.id)
                : api.closeTab(tab.id),
          );
        },
        child: Padding(
          padding: EdgeInsets.only(left: 16.0 * depth),
          child: Draggable<Dragged>(
            maxSimultaneousDrags: PressTarget.drags,
            data: Dragged.tab(tab.id),
            onDragStarted: () => Caffeine.of(context).fire(dragStarted, null),
            onDragEnd: (_) => Caffeine.of(context).fire(dragEnded, null),
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: DragFeedback(tab: tab),
            childWhenDragging: Opacity(opacity: 0.3, child: row),
            child: MouseRegion(
              onEnter: (_) => context.scopeOf.fire(
                hoverChanged,
                Hover(tab.id, context.rowTop),
              ),
              onExit: (_) => context.scopeOf.fire(hoverLeft, tab.id),
              child: GestureDetector(
                onSecondaryTapUp: (_) =>
                    unawaited(api.tabMenu(tab.id, context.rowTop)),
                onLongPress: () =>
                    unawaited(api.tabMenu(tab.id, context.rowTop)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {},
                  child: row,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.tab,
    required this.tier,
    required this.editing,
    required this.selected,
    required this.onPressed,
    required this.onReleased,
    this.handle,
  });

  final TabView tab;
  final TierKind tier;
  final bool editing;
  final bool selected;
  final VoidCallback? onPressed;
  final VoidCallback? onReleased;
  final Widget? handle;

  @override
  Widget build(BuildContext context) {
    final leading = Row(
      children: [
        LiveDot(live: tab.live),
        const SizedBox(width: 6),
        LoadingRing(
          active: tab.loading,
          child: TabIcon(tab: tab, fading: Settled.of(context)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: editing
              ? RenameField(
                  initial: tab.title,
                  onCommit: (name) => context
                      .state(host, listen: false)
                      .renameTab(tab.id, name),
                )
              : Text(
                  tab.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: context.palette.text),
                ),
        ),
      ],
    );
    final palette = context.palette;
    return MeasuredSelection(
      selected: selected,
      child: Container(
        height: rowHeight,
        margin: Device.phone ? const EdgeInsets.only(bottom: 4) : null,
        decoration: Device.phone
            ? BoxDecoration(
                color: selected
                    ? palette.selected
                    : palette.raised.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        padding: const EdgeInsets.only(left: 2, right: 4),
        child: Row(
          children: [
            Expanded(
              child: PressTarget(
                onPressed: onPressed,
                onReleased: onReleased,
                child: SizedBox(height: rowHeight, child: leading),
              ),
            ),
            if (tab.localhost) const DevBadge(),
            if (tab.awayFromHome) HomeButton(tab: tab),
            if (tab.audible)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Equaliser(),
              ),
            TrailingButton(tab: tab, tier: tier),
            ?handle,
          ],
        ),
      ),
    );
  }
}

extension ScopeOfContext on BuildContext {
  Scope get scopeOf => Caffeine.of(this);
}

class _Swiped extends StatelessWidget {
  const _Swiped({
    required this.enabled,
    required this.onClose,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) => enabled
      ? SwipeToClose(
          onClose: onClose,
          child: Pressable(scale: 0.97, child: child),
        )
      : child;
}
