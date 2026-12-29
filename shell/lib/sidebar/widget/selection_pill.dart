import "dart:async";

import "package:flutter/rendering.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/widget/animated_rows.dart";

/// How long the selection takes to glide from one row to the next.
const pillGlide = Duration(milliseconds: 110);

/// Draws one selection pill under a list of rows. The pill is pinned to the
/// selected row through a layer link, so it moves with that row on the very
/// frame the row moves, whether the list scrolls, a row above opens or closes,
/// or a folder folds; when the selection changes it glides from the old row to
/// the new.
class SelectionHost extends StatefulWidget {
  const SelectionHost({required this.child, super.key, this.radius = 8});

  final Widget child;
  final double radius;

  @override
  State<SelectionHost> createState() => _SelectionHostState();
}

class _SelectionHostState extends State<SelectionHost>
    with SingleTickerProviderStateMixin {
  final _owner = ValueNotifier<Object?>(null);
  late final _glide = AnimationController(vsync: this, duration: pillGlide);
  late final _curve = CurvedAnimation(
    parent: _glide,
    curve: Curves.easeOutCubic,
  );
  Rect _from = Rect.zero;
  RenderBox? _ownerBox;
  DateTime? _releasedAt;

  /// A pill let go this recently still glides to the row that takes it next,
  /// since the old row may give it up a moment before the new one claims it.
  static const _handover = Duration(milliseconds: 100);

  @override
  void dispose() {
    _glide.dispose();
    _owner.dispose();
    super.dispose();
  }

  RenderBox? get _hostBox => context.findRenderObject() as RenderBox?;

  Rect? _rectOf(RenderBox? box) {
    final host = _hostBox;
    if (box == null ||
        !box.attached ||
        !box.hasSize ||
        host == null ||
        !host.attached) {
      return null;
    }
    return box.localToGlobal(Offset.zero, ancestor: host) & box.size;
  }

  /// Where the pill is drawn right now, in the host's coordinates: on its row,
  /// or on its way there from the row it last stood on.
  Rect? get _shown {
    final row = _rectOf(_ownerBox);
    if (row == null) {
      return null;
    }
    final at = Rect.lerp(_from, Offset.zero & row.size, _curve.value)!;
    return at.shift(row.topLeft);
  }

  void claim(Object owner, RenderBox box) {
    if (_owner.value == owner) {
      return;
    }
    final next = _rectOf(box);
    if (next == null) {
      return;
    }
    final released = _releasedAt;
    final handing =
        _owner.value != null ||
        (released != null && DateTime.now().difference(released) < _handover);
    final shown = handing ? _shown : null;
    if (shown != null) {
      _from = shown.shift(-next.topLeft);
      _glide.forward(from: 0);
    } else {
      _from = Offset.zero & next.size;
      _glide.value = 1;
    }
    _ownerBox = box;
    _releasedAt = null;
    _owner.value = owner;
  }

  void release(Object owner) {
    if (_owner.value == owner) {
      _owner.value = null;
      _releasedAt = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) => _SelectionScope(
    state: this,
    child: Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _PillPainter(
                this,
                BoxDecoration(
                  color: context.palette.selected,
                  borderRadius: BorderRadius.circular(widget.radius),
                  boxShadow: context.palette.lift,
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    ),
  );
}

/// Paints the pill where its row was laid out this very frame. Painting comes
/// after all layout, so reading the row's place here never lags behind it.
class _PillPainter extends CustomPainter {
  _PillPainter(this.host, this.decoration)
    : super(repaint: Listenable.merge([host._curve, host._owner]));

  final _SelectionHostState host;
  final BoxDecoration decoration;

  @override
  void paint(Canvas canvas, Size size) {
    if (host._owner.value == null) {
      return;
    }
    final rect = host._shown;
    if (rect == null) {
      return;
    }
    decoration.createBoxPainter().paint(
      canvas,
      rect.topLeft,
      ImageConfiguration(size: rect.size),
    );
  }

  @override
  bool shouldRepaint(_PillPainter old) =>
      old.host != host || old.decoration != decoration;
}

class _SelectionScope extends InheritedWidget {
  const _SelectionScope({required this.state, required super.child});

  final _SelectionHostState state;

  static _SelectionHostState? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SelectionScope>()?.state;

  @override
  bool updateShouldNotify(_SelectionScope old) => state != old.state;
}

/// A row that can hold the selection pill. When it becomes selected it takes
/// the pill, scrolls itself into view if it is out of sight, and tells the
/// window where it is shown so a new page can grow out of it.
class MeasuredSelection extends StatefulWidget {
  const MeasuredSelection({
    required this.selected,
    required this.child,
    super.key,
  });

  final bool selected;
  final Widget child;

  @override
  State<MeasuredSelection> createState() => _MeasuredSelectionState();
}

class _MeasuredSelectionState extends State<MeasuredSelection> {
  static const settleFrames = 24;
  _SelectionHostState? _host;
  Rect? _reported;
  Timer? _settle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _host = _SelectionScope.of(context);
  }

  @override
  void initState() {
    super.initState();
    if (widget.selected) {
      _take();
    }
  }

  @override
  void didUpdateWidget(MeasuredSelection old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) {
      _take();
    } else if (!widget.selected && old.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.selected) {
          _host?.release(this);
        }
      });
    }
  }

  @override
  void dispose() {
    _settle?.cancel();
    _host?.release(this);
    super.dispose();
  }

  /// Takes the pill after this frame's layout, when the row's place is known,
  /// then keeps telling the window where it is while it settles.
  void _take() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.selected) {
        return;
      }
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        return;
      }
      _host?.claim(this, box);
      _reveal();
      _measureSoon(settleFrames, null);
      _settle?.cancel();
      _settle = Timer(rowMotion, () {
        if (mounted && widget.selected) {
          _reveal();
        }
      });
    });
  }

  void _reveal() => revealRow(context);

  @override
  Widget build(BuildContext context) => widget.child;

  void _measureSoon(int left, Rect? previous) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rect = _measure();
      if (rect == null) {
        return;
      }
      if (rect != previous && left > 0) {
        WidgetsBinding.instance.scheduleFrame();
        _measureSoon(left - 1, rect);
      }
    });
  }

  Rect? _measure() {
    if (!mounted || !widget.selected) {
      return null;
    }
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return null;
    }
    final shown = box.localToGlobal(Offset.zero) & box.size;
    if (shown != _reported) {
      _reported = shown;
      unawaited(_report(shown));
    }
    return shown;
  }

  Future<void> _report(Rect shown) async {
    try {
      await context
          .state(host, listen: false)
          .selectionShown(shown.top, shown.height);
    } on Object catch (_) {
      return;
    }
  }
}

/// Scrolls the list just enough to show the row at [context] whole, as a new
/// tab added at the bottom of a long list is brought into view.
void revealRow(BuildContext context, {double margin = 8}) {
  if (!context.mounted) {
    return;
  }
  final box = context.findRenderObject() as RenderBox?;
  final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
  if (box == null || !box.attached || scrollable == null) {
    return;
  }
  final viewport = RenderAbstractViewport.maybeOf(box);
  final position = scrollable.position;
  if (viewport == null || !position.hasContentDimensions) {
    return;
  }
  final top = viewport.getOffsetToReveal(box, 0).offset - margin;
  final bottom = viewport.getOffsetToReveal(box, 1).offset + margin;
  final pixels = position.pixels;
  final target = pixels > top
      ? top
      : pixels < bottom
      ? bottom
      : null;
  if (target == null) {
    return;
  }
  final clamped = target.clamp(
    position.minScrollExtent,
    position.maxScrollExtent,
  );
  if ((clamped - pixels).abs() < 0.5) {
    return;
  }
  unawaited(
    position.animateTo(
      clamped,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    ),
  );
}
