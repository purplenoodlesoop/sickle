import "dart:async";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/frame_probe.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/model/row_memo.dart";
import "package:shell/sidebar/store/hover.dart";
import "package:shell/sidebar/widget/animated_rows.dart";
import "package:shell/sidebar/widget/drop_line.dart";
import "package:shell/sidebar/widget/folder_row.dart";
import "package:shell/sidebar/widget/selection_pill.dart";
import "package:shell/sidebar/widget/split_row.dart";
import "package:shell/sidebar/widget/tab_row.dart";

class LiveTiers extends StatefulWidget {
  const LiveTiers({super.key});

  @override
  State<LiveTiers> createState() => _LiveTiersState();
}

class _LiveTiersState extends State<LiveTiers> {
  static const settleAfter = Duration(milliseconds: 300);
  final _memo = RowMemo();
  String? _spaceId;
  var _settled = false;

  @override
  Widget build(BuildContext context) {
    final view = context.state(tiers);
    final spaceId = context.state(spaceView)?.spaceId;
    if (spaceId != _spaceId) {
      _spaceId = spaceId;
      _settled = false;
    }
    if (!_settled && view?.spaceId == spaceId) {
      unawaited(
        Future<void>.delayed(settleAfter).then((_) {
          if (mounted && !_settled && _spaceId == spaceId) {
            setState(() => _settled = true);
          }
        }),
      );
    }
    return Settled(
      settled: _settled,
      child: TiersList(
        key: ValueKey(spaceId),
        pinned: (view?.pinned ?? const <ItemView>[]).toIList(),
        today: (view?.today ?? const <ItemView>[]).toIList(),
        closing: context.state(closing),
        live: true,
        memo: _memo,
      ),
    );
  }
}

class Settled extends InheritedWidget {
  const Settled({required this.settled, required super.child, super.key});

  final bool settled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Settled>()?.settled ?? false;

  @override
  bool updateShouldNotify(Settled old) => settled != old.settled;
}

class TiersList extends StatelessWidget {
  const TiersList({
    required this.pinned,
    required this.today,
    required this.live,
    super.key,
    this.closing = const ISetConst({}),
    this.memo,
  });

  TiersList.of(TiersView tiers, {super.key})
    : pinned = tiers.pinned.toIList(),
      today = tiers.today.toIList(),
      closing = const ISetConst({}),
      live = false,
      memo = null;

  final IList<ItemView> pinned;
  final IList<ItemView> today;
  final ISet<String> closing;
  final bool live;
  final RowMemo? memo;

  @override
  Widget build(BuildContext context) {
    final items = pinned;
    final todayTabs = today;
    final memo = (this.memo ?? RowMemo())
      ..keep([
        for (final item in items) item.id,
        for (final item in todayTabs) item.id,
      ]);
    final animate = live && Settled.of(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (note) {
        if (note case ScrollUpdateNotification(depth: 0, :final metrics)) {
          FrameProbe.current?.scrolled(metrics.pixels);
        }
        if (live && note.depth == 0) {
          switch (note) {
            case ScrollStartNotification():
              context.scopeOf.fire(sidebarScrolled, true);
            case ScrollEndNotification():
              context.scopeOf.fire(sidebarScrolled, false);
          }
        }
        return false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: RepaintBoundary(
          child: SelectionHost(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedRows(
                  animate: animate,
                  leaving: closing,
                  rows: [
                    for (final item in items)
                      (
                        item.id,
                        memo.row(item.id, (
                          item,
                          live,
                        ), () => _PinnedItem(item, live: live)),
                      ),
                  ],
                ),
                DropLine(
                  spot: DropSpot(tier: TierKind.pinned, index: items.rootCount),
                  wide: items.isEmpty,
                ),
                const _TodayHeader(),
                AnimatedRows(
                  animate: animate,
                  leaving: closing,
                  revealArrivals: true,
                  rows: [
                    for (final (index, item) in todayTabs.indexed)
                      (
                        item.id,
                        memo.row(item.id, (
                          item,
                          live,
                          index,
                        ), () => _TodayItem(item, live: live, index: index)),
                      ),
                  ],
                ),
                DropLine(
                  spot: DropSpot(tier: TierKind.today, index: todayTabs.length),
                  wide: todayTabs.isEmpty,
                ),
                const _NewTabRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension ItemIdentity on ItemView {
  String get id => tab?.id ?? splitId ?? folderId ?? "";
}

extension on IList<ItemView> {
  int get rootCount => where((i) => i.depth == 0).length;
}

class _TodayItem extends StatelessWidget {
  const _TodayItem(this.item, {required this.live, required this.index});

  final ItemView item;
  final bool live;
  final int index;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropLine(
        spot: DropSpot(tier: TierKind.today, index: index),
      ),
      RowDrop(
        before: DropSpot(tier: TierKind.today, index: index),
        after: DropSpot(tier: TierKind.today, index: index + 1),
        child: switch (item.tab) {
          final TabView tab => TabRow(
            tab: tab,
            tier: TierKind.today,
            highlighted: live ? null : tab.selected,
          ),
          null => SplitRow(item: item, tier: TierKind.today),
        },
      ),
    ],
  );
}

class _PinnedItem extends StatelessWidget {
  const _PinnedItem(this.item, {required this.live});

  final ItemView item;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final spot = DropSpot(
      tier: TierKind.pinned,
      index: item.index,
      folderId: item.parentFolderId,
    );
    final child = switch ((item.tab, item.splitId)) {
      (final TabView tab, _) => TabRow(
        tab: tab,
        tier: TierKind.pinned,
        depth: item.depth,
        highlighted: live ? null : tab.selected,
      ),
      (null, final String _) => SplitRow(item: item, tier: TierKind.pinned),
      (null, null) => FolderRow(item: item),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropLine(spot: spot, depth: item.depth),
        RowDrop(
          before: spot,
          after: item.folderId == null || item.tab != null
              ? spot.copyWith(index: spot.index + 1)
              : null,
          child: child,
        ),
      ],
    );
  }
}

class Appear extends StatelessWidget {
  const Appear({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: Settled.of(context) ? 0 : 1, end: 1),
    duration: const Duration(milliseconds: 100),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, t, child) => ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: t,
        child: Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset((1 - t) * -8, 0),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, right: 4),
    child: SizedBox(
      height: Device.phone ? 24 : rowHeight,
      child: Row(
        children: [
          Expanded(
            child: Text(
              (context.state(spaceView)?.spaceName ?? "Today").toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          _ArchiveNowButton(),
        ],
      ),
    ),
  );
}

class _ArchiveNowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final selected = context.state(selectedId);
    final items = context.state(today);
    final others = items
        .map((item) => item.tab?.id ?? item.splitId)
        .nonNulls
        .where((id) => id != selected)
        .toIList();
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Tooltip(
      message: "Archive the other Today tabs",
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: others.isEmpty
            ? null
            : () {
                final hostApi = context.state(host, listen: false);
                for (final id in others) {
                  context.scopeOf.fire(closePressed, id);
                  unawaited(hostApi.closeTab(id));
                }
              },
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            Icons.cleaning_services_outlined,
            size: 13,
            color: context.palette.faint,
          ),
        ),
      ),
    );
  }
}

class _NewTabRow extends StatelessWidget {
  const _NewTabRow();

  @override
  Widget build(BuildContext context) => Tooltip(
    message: "New tab (⌘T)",
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () =>
          unawaited(context.state(host, listen: false).openCommandBar(null)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: Icon(Icons.add, size: 16, color: context.palette.muted),
            ),
            const SizedBox(width: 8),
            Text(
              "New tab",
              style: TextStyle(color: context.palette.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
