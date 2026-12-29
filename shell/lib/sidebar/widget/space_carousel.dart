import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/swipe.dart";
import "package:shell/sidebar/store/swipe.dart";
import "package:shell/sidebar/widget/tiers_list.dart";

class SpaceCarousel extends StatelessWidget {
  const SpaceCarousel({super.key});

  static const duration = Duration(milliseconds: 180);

  /// The live list keeps one state, its scroll position included, as it moves
  /// between standing alone and riding a swipe, so a small sideways scroll that
  /// springs back leaves the list where it was.
  static final _live = GlobalKey(debugLabel: "liveTiers");

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final state = context.state(swipe);
      final order = context.state(spaces);
      final cache = context.state(spaceTiers);
      final left = cache.pane(order.neighbour(state.shownId, -1));
      final right = cache.pane(order.neighbour(state.shownId, 1));
      final live = LiveTiers(key: _live);
      return switch (state.phase) {
        SwipeIdle() || SwipeScrolling() => live,
        SwipeDragging(:final offset) => _Panes(
          width: width,
          offset: offset.clamp(-width, width),
          current: live,
          left: left,
          right: right,
        ),
        SwipeSettling(
          :final from,
          :final towards,
          :final enteringId,
          :final leaving,
        ) =>
          _Settle(
            key: ValueKey(state.phase),
            from: from,
            to: towards * width,
            builder: (offset) => _Panes(
              width: width,
              offset: offset,
              current: leaving == null ? live : TiersList.of(leaving),
              left: towards > 0
                  ? _entering(state, enteringId, cache, live: leaving != null)
                  : left,
              right: towards < 0
                  ? _entering(state, enteringId, cache, live: leaving != null)
                  : right,
            ),
          ),
        SwipeWaiting(:final enteringId) => cache.pane(enteringId) ?? live,
      };
    },
  );

  /// The Space sliding in; when it is already the one shown its list is the
  /// live one, which keeps its key unless the live list is still on screen.
  Widget? _entering(
    SpaceSwipe state,
    String? id,
    IMap<String, TiersView> cache, {
    required bool live,
  }) {
    if (id == null) {
      return null;
    }
    if (state.shownId != id) {
      return cache.pane(id);
    }
    return live ? LiveTiers(key: _live) : const LiveTiers();
  }
}

class _Panes extends StatelessWidget {
  const _Panes({
    required this.width,
    required this.offset,
    required this.current,
    required this.left,
    required this.right,
  });

  final double width;
  final double offset;
  final Widget current;
  final Widget? left;
  final Widget? right;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      children: [
        if (left case final pane?)
          Positioned(
            left: offset - width,
            top: 0,
            bottom: 0,
            width: width,
            child: pane,
          ),
        Positioned(
          left: offset,
          top: 0,
          bottom: 0,
          width: width,
          child: current,
        ),
        if (right case final pane?)
          Positioned(
            left: offset + width,
            top: 0,
            bottom: 0,
            width: width,
            child: pane,
          ),
      ],
    ),
  );
}

class _Settle extends StatefulWidget {
  const _Settle({
    required this.from,
    required this.to,
    required this.builder,
    super.key,
  });

  final double from;
  final double to;
  final Widget Function(double offset) builder;

  @override
  State<_Settle> createState() => _SettleState();
}

class _SettleState extends State<_Settle> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SpaceCarousel.duration,
  );
  late final _offset = Tween<double>(
    begin: widget.from,
    end: widget.to,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Caffeine.of(context).fire(swipeSettled, null);
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _offset,
    builder: (context, _) => widget.builder(_offset.value),
  );
}

extension on IMap<String, TiersView> {
  Widget? pane(String? id) {
    final found = id == null ? null : this[id];
    return found == null ? null : TiersList.of(found);
  }
}
