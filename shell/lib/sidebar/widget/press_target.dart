import "dart:async";

import "package:flutter/gestures.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:shell/app/device.dart";

class PressTarget extends StatelessWidget {
  const PressTarget({
    required this.child,
    this.onPressed,
    this.onReleased,
    this.behavior = HitTestBehavior.opaque,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onReleased;
  final HitTestBehavior behavior;

  static int? get drags => Device.phone ? 0 : null;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: behavior,
    onPointerDown: (event) {
      if (event.kind != PointerDeviceKind.touch &&
          event.buttons == kPrimaryButton) {
        onPressed?.call();
      }
    },
    onPointerUp: (event) {
      if (event.kind != PointerDeviceKind.touch) {
        onReleased?.call();
      }
    },
    child: GestureDetector(
      behavior: behavior,
      onTapUp: (details) {
        if (details.kind == PointerDeviceKind.touch) {
          unawaited(HapticFeedback.selectionClick());
          onPressed?.call();
          onReleased?.call();
        }
      },
      child: child,
    ),
  );
}
