import "dart:io";

import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";

class TabIcon extends StatelessWidget {
  const TabIcon({
    required this.tab,
    super.key,
    this.size = 16,
    this.fading = true,
  });

  final TabView tab;
  final double size;
  final bool fading;

  static const fade = Duration(milliseconds: 160);

  /// The old glyph stays whole while the new one fades in over it, and only
  /// then fades away, so the icon never dips to nothing while a favicon
  /// decodes.
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: fading ? fade : Duration.zero,
    switchInCurve: const Interval(0, 0.6, curve: Curves.easeOut),
    switchOutCurve: const Interval(0, 0.4, curve: Curves.easeIn),
    child: KeyedSubtree(
      key: ValueKey(tab.emoji ?? tab.faviconUrl ?? "globe"),
      child: _Glyph(tab: tab, size: size),
    ),
  );
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.tab, required this.size});

  final TabView tab;
  final double size;

  @override
  Widget build(BuildContext context) {
    final emoji = tab.emoji;
    if (emoji != null) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(emoji, style: TextStyle(fontSize: size - 2)),
        ),
      );
    }
    final favicon = tab.faviconUrl;
    if (favicon == null) {
      return Icon(Icons.public, size: size, color: context.palette.muted);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.file(
        File(favicon),
        width: size,
        height: size,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            Icon(Icons.public, size: size, color: context.palette.muted),
      ),
    );
  }
}
