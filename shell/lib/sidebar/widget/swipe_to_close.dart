import "dart:async";

import "package:flutter/physics.dart";
import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";

class SwipeToClose extends StatefulWidget {
  const SwipeToClose({required this.onClose, required this.child, super.key});

  final VoidCallback onClose;
  final Widget child;

  @override
  State<SwipeToClose> createState() => _SwipeToCloseState();
}

class _SwipeToCloseState extends State<SwipeToClose>
    with SingleTickerProviderStateMixin {
  late final _offset = AnimationController.unbounded(vsync: this);
  var _width = 1.0;
  var _armed = false;

  void _drag(DragUpdateDetails details) {
    _offset.value = (_offset.value + details.delta.dx).clamp(-_width, 0);
    final armed = _offset.value < -_width * 0.35;
    if (armed != _armed) {
      _armed = armed;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  Future<void> _release(DragEndDetails details) async {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final closing = _armed || velocity < -900;
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 500,
      ratio: closing ? 1 : 0.7,
    );
    if (closing) {
      unawaited(HapticFeedback.mediumImpact());
      await _offset.animateWith(
        SpringSimulation(spring, _offset.value, -_width, velocity),
      );
      widget.onClose();
    } else {
      await _offset.animateWith(
        SpringSimulation(spring, _offset.value, 0, velocity),
      );
    }
    _armed = false;
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _width = constraints.maxWidth;
      return GestureDetector(
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: (d) => unawaited(_release(d)),
        child: AnimatedBuilder(
          animation: _offset,
          builder: (context, row) {
            final pulled = (-_offset.value / (_width * 0.35)).clamp(0.0, 1.0);
            return Stack(
              children: [
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Transform.scale(
                        scale: 0.6 + pulled * 0.5,
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                          color: context.palette.muted.withValues(
                            alpha: pulled,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(_offset.value, 0),
                  child: row,
                ),
              ],
            );
          },
          child: widget.child,
        ),
      );
    },
  );
}
