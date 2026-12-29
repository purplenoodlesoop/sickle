import "dart:math";

import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/sidebar/widget/pressable.dart";

enum HeaderMotion { none, spin, nudgeLeft, nudgeRight }

class HeaderButton extends StatefulWidget {
  const HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
    this.enabled = true,
    this.size = 14,
    this.motion = HeaderMotion.none,
  });

  final IconData icon;
  final double size;
  final String tooltip;
  final VoidCallback onTap;
  final bool enabled;
  final HeaderMotion motion;

  @override
  State<HeaderButton> createState() => _HeaderButtonState();
}

class _HeaderButtonState extends State<HeaderButton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.motion == HeaderMotion.spin
        ? const Duration(milliseconds: 260)
        : const Duration(milliseconds: 140),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tap() {
    if (widget.motion != HeaderMotion.none) {
      _controller.forward(from: 0);
    }
    widget.onTap();
  }

  Widget _moved(Widget icon) => AnimatedBuilder(
    animation: _controller,
    child: icon,
    builder: (context, child) {
      final value = _controller.value;
      final t = Curves.easeOutCubic.transform(value);
      final nudge = 4 * Curves.easeOut.transform(sin(value * pi));
      return switch (widget.motion) {
        HeaderMotion.none => child!,
        HeaderMotion.spin => Transform.rotate(angle: t * 2 * pi, child: child),
        HeaderMotion.nudgeLeft => Transform.translate(
          offset: Offset(-nudge, 0),
          child: child,
        ),
        HeaderMotion.nudgeRight => Transform.translate(
          offset: Offset(nudge, 0),
          child: child,
        ),
      };
    },
  );

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    child: Pressable(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: widget.enabled ? _tap : null,
        child: SizedBox(
          width: 28,
          height: 28,
          child: _moved(
            Icon(
              widget.icon,
              size: widget.size,
              color: widget.enabled
                  ? context.palette.muted
                  : context.palette.faint,
            ),
          ),
        ),
      ),
    ),
  );
}
