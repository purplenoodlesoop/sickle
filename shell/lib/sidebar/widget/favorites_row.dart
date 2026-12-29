import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/model/hover.dart";
import "package:shell/sidebar/model/row_memo.dart";
import "package:shell/sidebar/store/drag.dart";
import "package:shell/sidebar/store/hover.dart";
import "package:shell/sidebar/widget/flight_layer.dart";
import "package:shell/sidebar/widget/icon_pop.dart";
import "package:shell/sidebar/widget/live_dot.dart";
import "package:shell/sidebar/widget/press_target.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/sidebar/widget/row_geometry.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class FavoritesRow extends StatefulWidget {
  const FavoritesRow({super.key});

  @override
  State<FavoritesRow> createState() => _FavoritesRowState();
}

class _FavoritesRowState extends State<FavoritesRow> {
  final _memo = RowMemo();

  @override
  Widget build(BuildContext context) {
    final tabs = context.state(favorites);
    final api = context.state(host, listen: false);
    _memo.keep(tabs.map((tab) => tab.id));
    return DragTarget<Dragged>(
      onWillAcceptWithDetails: (details) => details.data is DraggedTab,
      onAcceptWithDetails: (details) {
        if (details.data case DraggedTab(:final id)) {
          unawaited(api.moveTab(id, TierKind.favorites, null, tabs.length));
        }
      },
      builder: (context, candidates, _) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints(minHeight: 36),
        decoration: BoxDecoration(
          color: candidates.isNotEmpty
              ? context.palette.hover
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: tabs.isEmpty
            ? Center(
                child: Text(
                  "Drop tabs here to keep them everywhere",
                  style: TextStyle(fontSize: 11, color: context.palette.faint),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final columns = tabs.length.clamp(1, 4);
                  final cell =
                      (constraints.maxWidth - 4 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final (index, tab) in tabs.indexed)
                        _FavoriteSlot(
                          index: index,
                          tab: tab,
                          child: _memo.row(tab.id, (
                            tab,
                            cell,
                          ), () => _Favorite(tab: tab, width: cell)),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _FavoriteSlot extends StatefulWidget {
  const _FavoriteSlot({
    required this.index,
    required this.tab,
    required this.child,
  });

  final int index;
  final TabView tab;
  final Widget child;

  @override
  State<_FavoriteSlot> createState() => _FavoriteSlotState();
}

class _FavoriteSlotState extends State<_FavoriteSlot> {
  bool? _after;

  bool _afterSide(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) {
      return false;
    }
    return box.globalToLocal(global).dx > box.size.width / 2;
  }

  @override
  Widget build(BuildContext context) => DragTarget<Dragged>(
    onWillAcceptWithDetails: (details) =>
        details.data is DraggedTab &&
        details.data != Dragged.tab(widget.tab.id),
    onMove: (details) {
      final after = _afterSide(details.offset);
      if (after != _after) {
        setState(() => _after = after);
      }
    },
    onLeave: (_) => setState(() => _after = null),
    onAcceptWithDetails: (details) {
      final after = _afterSide(details.offset);
      setState(() => _after = null);
      if (details.data case DraggedTab(:final id)) {
        unawaited(
          context
              .state(host, listen: false)
              .moveTab(
                id,
                TierKind.favorites,
                null,
                after ? widget.index + 1 : widget.index,
              ),
        );
      }
    },
    builder: (context, candidates, _) => Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (candidates.isNotEmpty && _after != null)
          Positioned(
            top: 2,
            bottom: 2,
            left: _after! ? null : -3,
            right: _after! ? -3 : null,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: context.palette.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Favorite extends StatefulWidget {
  const _Favorite({required this.tab, required this.width});

  final TabView tab;
  final double width;

  @override
  State<_Favorite> createState() => _FavoriteState();
}

class _FavoriteState extends State<_Favorite> {
  static const lifted = [
    BoxShadow(color: Color(0x59000000), blurRadius: 10, offset: Offset(0, 4)),
  ];
  var _hovered = false;

  TabView get tab => widget.tab;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final selected = context.state(selectedId) == tab.id;
    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: 36,
      transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
      decoration: BoxDecoration(
        color: selected ? context.palette.selected : context.palette.raised,
        borderRadius: BorderRadius.circular(8),
        boxShadow: _hovered ? lifted : context.palette.lift,
      ),
      child: Stack(
        children: [
          Center(
            child: IconPop(
              loading: tab.loading,
              child: TabIcon(tab: tab, size: 18),
            ),
          ),
          if (tab.live)
            const Positioned(left: 5, top: 5, child: LiveDot(live: true)),
        ],
      ),
    );
    return RowAnchor(
      id: tab.id,
      tier: TierKind.favorites,
      child: Draggable<Dragged>(
        maxSimultaneousDrags: PressTarget.drags,
        data: Dragged.tab(tab.id),
        onDragStarted: () => Caffeine.of(context).fire(dragStarted, null),
        onDragEnd: (_) => Caffeine.of(context).fire(dragEnded, null),
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 44, child: tile),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: tile),
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _hovered = true);
            Caffeine.of(
              context,
            ).fire(hoverChanged, Hover(tab.id, context.rowTop));
          },
          onExit: (_) {
            setState(() => _hovered = false);
            Caffeine.of(context).fire(hoverLeft, tab.id);
          },
          child: PressTarget(
            behavior: HitTestBehavior.deferToChild,
            onPressed: () {
              Caffeine.of(context).fire(selectPressed, tab.id);
              unawaited(api.selectTab(tab.id));
            },
            child: GestureDetector(
              onSecondaryTapUp: (_) =>
                  unawaited(api.tabMenu(tab.id, context.rowTop)),
              onLongPress: () => unawaited(api.tabMenu(tab.id, context.rowTop)),
              child: Pressable(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {},
                  child: tile,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
