import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/sidebar/widget/selection_pill.dart";

/// How long a row takes to open or close. Every row that comes or goes in one
/// update moves together, so a folder's children open and close as one block
/// and the rows below slide rather than jump.
const rowMotion = Duration(milliseconds: 120);

/// A column of keyed rows that animates the difference between one list and the
/// next: a new row opens from nothing, a removed one closes where it stood, and
/// the rows around them are pushed along by the changing height.
class AnimatedRows extends StatefulWidget {
  const AnimatedRows({
    required this.rows,
    required this.animate,
    super.key,
    this.leaving = const ISetConst({}),
    this.revealArrivals = false,
  });

  final List<(String, Widget)> rows;

  /// Rows still in [rows] that are already on their way out, such as a tab
  /// whose close button was just pressed.
  final ISet<String> leaving;

  /// Off while a Space is first filling in, so its rows stand without opening.
  final bool animate;

  /// Whether a row arriving once the list stands scrolls itself into view when
  /// it has opened, as a tab opened in the background below the fold does.
  final bool revealArrivals;

  @override
  State<AnimatedRows> createState() => _AnimatedRowsState();
}

class _Slot {
  _Slot(this.controller, this.child, {this.arrived = false});

  final AnimationController controller;
  final bool arrived;
  Widget child;
  var _gone = false;

  late final Animation<double> size = CurvedAnimation(
    parent: controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late final Animation<double> fade = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.2, 1, curve: Curves.easeOut),
    reverseCurve: const Interval(0.4, 1, curve: Curves.easeIn),
  );
}

class _AnimatedRowsState extends State<AnimatedRows>
    with TickerProviderStateMixin {
  final _slots = <String, _Slot>{};
  var _order = <String>[];

  @override
  void initState() {
    super.initState();
    for (final (key, child) in widget.rows) {
      _slots[key] = _slot(child, opened: true);
    }
    _order = [for (final (key, _) in widget.rows) key];
    _follow(widget.leaving);
  }

  @override
  void didUpdateWidget(AnimatedRows old) {
    super.didUpdateWidget(old);
    final next = [for (final (key, _) in widget.rows) key];
    final present = next.toSet();
    for (final (key, child) in widget.rows) {
      final slot = _slots[key];
      if (slot == null) {
        _slots[key] = _slot(
          child,
          opened: !widget.animate,
          arrived: widget.animate && widget.revealArrivals,
        )..controller.forward();
      } else {
        slot
          ..child = child
          .._gone = false;
        if (!widget.leaving.contains(key)) {
          slot.controller.forward();
        }
      }
    }
    _order.where((key) => !present.contains(key)).forEach(_close);
    _follow(widget.leaving);
    _order = merged(_order, next);
  }

  void _follow(ISet<String> leaving) {
    for (final key in leaving) {
      if (_slots.containsKey(key)) {
        _close(key, remove: false);
      }
    }
  }

  _Slot _slot(Widget child, {required bool opened, bool arrived = false}) =>
      _Slot(
        AnimationController(
          vsync: this,
          duration: rowMotion,
          value: opened ? 1 : 0,
        ),
        child,
        arrived: arrived,
      );

  void _close(String key, {bool remove = true}) {
    final slot = _slots[key];
    if (slot == null || slot._gone) {
      return;
    }
    if (!widget.animate) {
      if (remove) {
        _drop(key);
      }
      return;
    }
    slot._gone = remove;
    slot.controller.reverse().whenCompleteOrCancel(() {
      if (mounted && slot._gone && slot.controller.isDismissed) {
        setState(() => _drop(key));
      }
    });
  }

  void _drop(String key) {
    _slots.remove(key)?.controller.dispose();
    _order = [
      for (final k in _order)
        if (k != key) k,
    ];
  }

  @override
  void dispose() {
    for (final slot in _slots.values) {
      slot.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final key in _order)
        if (_slots[key] case final slot?)
          KeyedSubtree(
            key: ValueKey(key),
            child: _Row(slot: slot),
          ),
    ],
  );
}

class _Row extends StatefulWidget {
  const _Row({required this.slot});

  final _Slot slot;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  @override
  void initState() {
    super.initState();
    if (widget.slot.arrived) {
      widget.slot.controller.addStatusListener(_opened);
    }
  }

  /// Once the arriving row stands at full height, the list shows it whole.
  void _opened(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    widget.slot.controller.removeStatusListener(_opened);
    WidgetsBinding.instance.addPostFrameCallback((_) => revealRow(context));
  }

  @override
  void dispose() {
    widget.slot.controller.removeStatusListener(_opened);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    return AnimatedBuilder(
      animation: slot.controller,
      child: slot.child,
      builder: (context, child) {
        final open = slot.controller.value == 1;
        return IgnorePointer(
          ignoring: slot.controller.status == AnimationStatus.reverse,
          child: ClipRect(
            clipBehavior: open ? Clip.none : Clip.hardEdge,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: slot.size.value,
              child: Opacity(opacity: slot.fade.value, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// The next list of keys with every key that left kept where it stood: after
/// the nearest key before it that is still there, so a closing row closes in
/// place.
List<String> merged(List<String> before, List<String> after) {
  final present = after.toSet();
  final result = [...after];
  String? anchor;
  var inserted = 0;
  for (final key in before) {
    if (present.contains(key)) {
      anchor = key;
      inserted = 0;
      continue;
    }
    final at = anchor == null ? 0 : result.indexOf(anchor) + 1;
    result.insert(at + inserted, key);
    inserted += 1;
  }
  return result;
}
