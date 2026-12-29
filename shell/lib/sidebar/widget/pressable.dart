import "package:flutter/physics.dart";
import "package:material_ui/material_ui.dart";

/// Presses to [scale] at once while the pointer is down and springs back on
/// release with a slight overshoot, so a click feels physical rather than
/// tweened.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, super.key, this.scale = 0.96});

  final Widget child;
  final double scale;

  static const spring = SpringDescription(mass: 1, stiffness: 600, damping: 28);

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  var _down = false;

  void _set(bool down) {
    if (down == _down) {
      return;
    }
    _down = down;
    if (down) {
      _scale.animateTo(
        widget.scale,
        duration: const Duration(milliseconds: 60),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scale.animateWith(
        SpringSimulation(Pressable.spring, _scale.value, 1, _scale.velocity),
      );
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
