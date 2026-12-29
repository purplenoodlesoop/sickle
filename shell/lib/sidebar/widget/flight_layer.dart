import "dart:math" as math;

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/flight.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class FlightHost extends StatefulWidget {
  const FlightHost({required this.child, super.key});

  final Widget child;

  @override
  State<FlightHost> createState() => _FlightHostState();
}

class _FlightHostState extends State<FlightHost> {
  final _rows = <String, (TierKind, BuildContext)>{};
  final _flight = ValueNotifier<Flight?>(null);
  final _archiving = ValueNotifier<Flight?>(null);
  final _pulse = ValueNotifier<int>(0);

  @override
  void dispose() {
    _flight.dispose();
    _archiving.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FlightScope(
    rows: _rows,
    flight: _flight,
    archiving: _archiving,
    pulse: _pulse,
    host: context,
    child: Stack(
      children: [
        widget.child,
        ValueListenableBuilder<Flight?>(
          valueListenable: _flight,
          builder: (context, flight, _) => flight == null
              ? const SizedBox.shrink()
              : _Ghost(
                  key: ValueKey(flight),
                  flight: flight,
                  landed: () => _flight.value = null,
                ),
        ),
        ValueListenableBuilder<Flight?>(
          valueListenable: _archiving,
          builder: (context, flight, _) => flight == null
              ? const SizedBox.shrink()
              : _Ghost(
                  key: ValueKey(flight),
                  flight: flight,
                  landed: () {
                    _archiving.value = null;
                    _pulse.value++;
                  },
                ),
        ),
      ],
    ),
  );
}

class FlightScope extends InheritedWidget {
  const FlightScope({
    required this.rows,
    required this.flight,
    required this.archiving,
    required this.pulse,
    required this.host,
    required super.child,
    super.key,
  });

  static const archiveAnchor = "archive-button";

  final Map<String, (TierKind, BuildContext)> rows;
  final ValueNotifier<Flight?> flight;
  final ValueNotifier<Flight?> archiving;
  final ValueNotifier<int> pulse;
  final BuildContext host;

  static FlightScope? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FlightScope>();

  Rect? rectOf(String id, TierKind tier) {
    final entry = rows[id];
    if (entry == null || entry.$1 != tier || !entry.$2.mounted) {
      return null;
    }
    final box = entry.$2.findRenderObject() as RenderBox?;
    final hostBox = host.findRenderObject() as RenderBox?;
    if (box == null || hostBox == null || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(Offset.zero, ancestor: hostBox) & box.size;
  }

  @override
  bool updateShouldNotify(FlightScope old) => false;
}

class RowAnchor extends StatefulWidget {
  const RowAnchor({
    required this.id,
    required this.tier,
    required this.child,
    super.key,
  });

  final String id;
  final TierKind tier;
  final Widget child;

  @override
  State<RowAnchor> createState() => _RowAnchorState();
}

class _RowAnchorState extends State<RowAnchor> {
  FlightScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = FlightScope.of(context);
  }

  @override
  Widget build(BuildContext context) {
    _scope?.rows[widget.id] = (widget.tier, context);
    return widget.child;
  }

  @override
  void dispose() {
    if (_scope?.rows[widget.id]?.$2 == context) {
      _scope?.rows.remove(widget.id);
    }
    super.dispose();
  }
}

class FlightTracker extends StatefulWidget {
  const FlightTracker({required this.child, super.key});

  final Widget child;

  @override
  State<FlightTracker> createState() => _FlightTrackerState();
}

class _FlightTrackerState extends State<FlightTracker> {
  TiersView? _last;

  @override
  Widget build(BuildContext context) {
    final next = context.state(tiers);
    final previous = _last;
    _last = next;
    if (previous != null &&
        next != null &&
        previous != next &&
        previous.spaceId == next.spaceId) {
      _launch(previous, next);
    }
    return widget.child;
  }

  void _launch(TiersView previous, TiersView next) {
    final scope = FlightScope.of(context);
    if (scope == null) {
      return;
    }
    final before = previous.tierOf;
    _archive(scope, previous, next);
    for (final MapEntry(key: id, value: tier) in next.tierOf.entries) {
      final was = before[id];
      if (was == null || was == tier) {
        continue;
      }
      final from = scope.rectOf(id, was);
      final tab = next.tabs.where((t) => t.id == id).firstOrNull;
      if (from == null || tab == null) {
        continue;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final to = scope.rectOf(id, tier);
        if (to != null) {
          scope.flight.value = Flight(
            tab: tab,
            from: from,
            to: to,
            fromTier: was,
            toTier: tier,
          );
        }
      });
      return;
    }
  }
}

extension on _FlightTrackerState {
  void _archive(FlightScope scope, TiersView previous, TiersView next) {
    final before = previous.tierOf;
    final gone = before.keys.where((id) => !next.tierOf.containsKey(id));
    if (gone.length != 1 || next.tierOf.length + 1 != before.length) {
      return;
    }
    final id = gone.single;
    final was = before[id];
    final tab = previous.tabs.where((t) => t.id == id).firstOrNull;
    if (was == null || was == TierKind.favorites || tab == null) {
      return;
    }
    final from = scope.rectOf(id, was);
    final to = scope.rectOf(FlightScope.archiveAnchor, TierKind.today);
    if (from == null || to == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scope.archiving.value = Flight(
        tab: tab,
        from: from,
        to: to,
        fromTier: was,
        toTier: was,
      );
    });
  }
}

class ArchivePulse extends StatefulWidget {
  const ArchivePulse({required this.child, super.key});

  final Widget child;

  @override
  State<ArchivePulse> createState() => _ArchivePulseState();
}

class _ArchivePulseState extends State<ArchivePulse>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  FlightScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = FlightScope.of(context);
    if (scope != _scope) {
      _scope?.pulse.removeListener(_pulse);
      _scope = scope;
      _scope?.pulse.addListener(_pulse);
    }
  }

  void _pulse() => _controller.forward(from: 0);

  @override
  void dispose() {
    _scope?.pulse.removeListener(_pulse);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.scale(
      scale: 1 + 0.3 * math.sin(math.pi * _controller.value),
      child: child,
    ),
    child: widget.child,
  );
}

class _Ghost extends StatelessWidget {
  const _Ghost({required this.flight, required this.landed, super.key});

  final Flight flight;
  final VoidCallback landed;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Rect?>(
    tween: RectTween(begin: flight.from, end: flight.to),
    duration: const Duration(milliseconds: 120),
    curve: Curves.easeOutCubic,
    onEnd: landed,
    builder: (context, rect, _) {
      final box = rect ?? flight.to;
      final tile = flight.toTier == TierKind.favorites;
      return Positioned.fromRect(
        rect: box,
        child: IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              color: context.palette.raised,
              borderRadius: BorderRadius.circular(8),
              boxShadow: context.palette.lift,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: tile
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                TabIcon(tab: flight.tab, size: tile ? 18 : 16),
                if (!tile) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      flight.tab.title,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.palette.text,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
