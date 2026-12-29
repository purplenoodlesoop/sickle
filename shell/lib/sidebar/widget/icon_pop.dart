import "dart:math" as math;

import "package:flutter/widgets.dart";

class IconPop extends StatefulWidget {
  const IconPop({required this.loading, required this.child, super.key});

  final bool loading;
  final Widget child;

  @override
  State<IconPop> createState() => _IconPopState();
}

class _IconPopState extends State<IconPop> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void didUpdateWidget(IconPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading && !widget.loading) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.scale(
      scale: 1 + 0.25 * math.sin(math.pi * _controller.value),
      child: child,
    ),
    child: widget.child,
  );
}
