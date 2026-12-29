import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/store/drag.dart";
import "package:shell/sidebar/widget/action_menu.dart";
import "package:shell/sidebar/widget/press_target.dart";
import "package:shell/sidebar/widget/row_geometry.dart";
import "package:shell/sidebar/widget/selection_pill.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class SplitRow extends StatelessWidget {
  const SplitRow({required this.item, required this.tier, super.key});

  final ItemView item;
  final TierKind tier;

  String get id => item.splitId ?? "";

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final panes = item.splitPanes ?? const <TabView>[];
    final selected = context.state(selectedId) == id;
    final grid = item.splitLayout == "grid";
    return DragTarget<Dragged>(
      onWillAcceptWithDetails: (details) =>
          details.data is DraggedTab && panes.length < 4,
      onAcceptWithDetails: (details) {
        if (details.data case DraggedTab(id: final tab)) {
          unawaited(api.addToSplit(id, tab));
        }
      },
      builder: (context, candidates, _) => GestureDetector(
        onSecondaryTapUp: (_) => unawaited(api.splitMenu(id, context.rowTop)),
        onLongPress: () => unawaited(api.splitMenu(id, context.rowTop)),
        child: MeasuredSelection(
          selected: selected,
          child: Container(
            margin: EdgeInsets.only(left: 16.0 * item.depth, bottom: 2),
            decoration: BoxDecoration(
              border: Border.all(
                color: candidates.isNotEmpty
                    ? context.palette.accent
                    : context.palette.faint,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 4, 0),
                  child: Row(
                    children: [
                      Icon(
                        grid ? Icons.grid_view : Icons.view_column_outlined,
                        size: 13,
                        color: context.palette.muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "SPLIT · ${panes.length}",
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                for (final pane in panes) _PaneRow(pane: pane, splitId: id),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaneRow extends StatelessWidget {
  const _PaneRow({required this.pane, required this.splitId});

  final TabView pane;
  final String splitId;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Draggable<Dragged>(
      maxSimultaneousDrags: PressTarget.drags,
      data: Dragged.tab(pane.id),
      onDragStarted: () => Caffeine.of(context).fire(dragStarted, null),
      onDragEnd: (_) => Caffeine.of(context).fire(dragEnded, null),
      affinity: Axis.vertical,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.palette.raised,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            pane.title,
            style: TextStyle(color: context.palette.text),
          ),
        ),
      ),
      child: GestureDetector(
        onSecondaryTapUp: (details) =>
            _menu(context, api, details.globalPosition),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTapDown: (_) => api.focusPane(pane.id),
          child: Container(
            height: 26,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: pane.selected ? context.palette.hover : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                TabIcon(tab: pane, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    pane.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: pane.live || pane.selected
                          ? context.palette.text
                          : context.palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, SidebarHost api, Offset at) async {
    await showActionMenu(context, at, [
      PopupMenuItem(
        value: () => api.popPane(pane.id),
        child: const Text("Pop out to a tab"),
      ),
      PopupMenuItem(
        value: () => api.copyTabs([pane.id], "url"),
        child: const Text("Copy link"),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: () => api.closeTab(pane.id),
        child: const Text("Close pane"),
      ),
    ]);
  }
}

extension SplitScope on BuildContext {
  Scope get splitScope => Caffeine.of(this);
}
