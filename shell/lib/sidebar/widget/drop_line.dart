import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/store/drag.dart";

class DropLine extends StatelessWidget {
  const DropLine({
    required this.spot,
    super.key,
    this.depth = 0,
    this.wide = false,
  });

  final DropSpot spot;
  final int depth;
  final bool wide;

  @override
  Widget build(BuildContext context) => DragTarget<Dragged>(
    onWillAcceptWithDetails: (_) => true,
    onAcceptWithDetails: (details) => details.data.drop(context, spot),
    builder: (context, candidates, _) {
      final active =
          candidates.isNotEmpty ||
          (Device.phone && context.state(dropHover) == spot);
      final armed = context.state(dragging);
      return Padding(
        padding: EdgeInsets.only(left: 16.0 * depth),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          height: Device.phone
              ? (wide ? 4 : 8)
              : (armed ? (wide ? 18 : 10) : 5),
          alignment: Alignment.center,
          child: DropMark(active: active, armed: armed),
        ),
      );
    },
  );
}

extension Dropping on Dragged {
  void drop(BuildContext context, DropSpot spot) {
    final api = context.state(host, listen: false);
    Caffeine.of(context).fire(dropHovered, null);
    switch (this) {
      case DraggedTab(:final id):
        unawaited(api.moveTab(id, spot.tier, spot.folderId, spot.index));
      case DraggedFolder(:final id):
        unawaited(api.moveFolder(id, spot.folderId, spot.index));
    }
  }
}

class RowDrop extends StatelessWidget {
  const RowDrop({
    required this.before,
    required this.child,
    super.key,
    this.after,
  });

  final DropSpot before;
  final DropSpot? after;
  final Widget child;

  DropSpot _spot(BuildContext context, Offset pointer) {
    final box = context.findRenderObject();
    final later = after;
    if (box is! RenderBox || later == null) {
      return before;
    }
    return box.globalToLocal(pointer).dy < box.size.height / 2 ? before : later;
  }

  @override
  Widget build(BuildContext context) => !Device.phone
      ? child
      : DragTarget<Dragged>(
          onWillAcceptWithDetails: (_) => true,
          onMove: (details) => Caffeine.of(
            context,
          ).fire(dropHovered, _spot(context, details.offset)),
          onAcceptWithDetails: (details) =>
              details.data.drop(context, _spot(context, details.offset)),
          builder: (_, _, _) => child,
        );
}

class DropMark extends StatelessWidget {
  const DropMark({required this.active, required this.armed, super.key});

  final bool active;
  final bool armed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOutCubic,
      height: 3,
      width: active ? constraints.maxWidth - 12 : 0,
      decoration: BoxDecoration(
        color: context.palette.accent,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}
