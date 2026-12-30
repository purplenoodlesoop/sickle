import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/view.dart";

class EmptySpace extends StatelessWidget {
  const EmptySpace({super.key});

  @override
  Widget build(BuildContext context) {
    final shown = context.state(tiers);
    final empty = shown != null && shown.selected == null;
    final palette = context.palette;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: empty ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        child: ColoredBox(
          color: palette.background,
          child: Center(
            child: Text(
              "Tap + to open a tab",
              style: TextStyle(fontSize: 17, color: palette.muted),
            ),
          ),
        ),
      ),
    );
  }
}
