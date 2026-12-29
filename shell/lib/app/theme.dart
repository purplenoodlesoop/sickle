import "package:material_ui/material_ui.dart";
import "package:shell/app/palette_seed.dart";

@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.background,
    required this.backgroundEnd,
    required this.raised,
    required this.hover,
    required this.selected,
    required this.text,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.danger,
    required this.dark,
    required this.gradient,
  });

  final Color background;
  final Color backgroundEnd;
  final Color raised;
  final Color hover;
  final Color selected;
  final Color text;
  final Color muted;
  final Color faint;
  final Color accent;
  final Color danger;
  final bool dark;
  final bool gradient;

  static const standard = Palette(
    background: Color(0xFF1B1826),
    backgroundEnd: Color(0xFF1B1826),
    raised: Color(0xFF26222F),
    hover: Color(0x1F9B8CFF),
    selected: Color(0x429B8CFF),
    text: Color(0xFFF2EEF8),
    muted: Color(0x99F2EEF8),
    faint: Color(0x55F2EEF8),
    accent: Color(0xFF9B8CFF),
    danger: Color(0xFFFF7A7A),
    dark: true,
    gradient: false,
  );

  factory Palette.of(PaletteSeed? from) {
    if (from == null) {
      return standard;
    }
    final seed = _parse(from.base);
    final chrome = _parse(from.background);
    final end = _parse(from.backgroundEnd) ?? chrome;
    if (seed == null || chrome == null || end == null) {
      return standard;
    }
    final dark = from.dark;
    final high = from.contrast;
    final hsl = HSLColor.fromColor(seed);
    final ink = dark ? Colors.white : Colors.black;
    final accent = hsl
        .withLightness(dark ? (high ? 0.78 : 0.72) : 0.42)
        .withSaturation(high ? 1 : 0.9)
        .toColor();
    return Palette(
      background: chrome,
      backgroundEnd: end,
      raised: Color.lerp(
        chrome,
        ink,
        high ? (dark ? 0.13 : 0.09) : (dark ? 0.07 : 0.05),
      )!,
      hover: accent.withValues(alpha: high ? 0.2 : (dark ? 0.12 : 0.1)),
      selected: accent.withValues(alpha: high ? 0.42 : (dark ? 0.26 : 0.2)),
      text: ink.withValues(alpha: high ? 1 : (dark ? 0.95 : 0.88)),
      muted: ink.withValues(alpha: high ? 0.8 : 0.6),
      faint: ink.withValues(alpha: high ? 0.5 : 0.33),
      accent: accent,
      danger: const Color(0xFFFF7A7A),
      dark: dark,
      gradient: end != chrome,
    );
  }

  static Color? _parse(String? hex) {
    if (hex == null) {
      return null;
    }
    final clean = hex.replaceFirst("#", "").trim();
    if (clean.length != 6) {
      return null;
    }
    final value = int.tryParse(clean, radix: 16);
    return value == null ? null : Color(0xFF000000 | value);
  }

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return Palette(
      background: mix(background, other.background),
      backgroundEnd: mix(backgroundEnd, other.backgroundEnd),
      raised: mix(raised, other.raised),
      hover: mix(hover, other.hover),
      selected: mix(selected, other.selected),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      faint: mix(faint, other.faint),
      accent: mix(accent, other.accent),
      danger: mix(danger, other.danger),
      dark: t < 0.5 ? dark : other.dark,
      gradient: t < 0.5 ? gradient : other.gradient,
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette =>
      Theme.of(this).extension<Palette>() ?? Palette.standard;
}

extension PaletteLift on Palette {
  List<BoxShadow> get lift => [
    BoxShadow(
      color: Colors.black.withValues(alpha: dark ? 0.28 : 0.1),
      blurRadius: 6,
      offset: const Offset(0, 1),
    ),
  ];
}

ThemeData sidebarTheme(Palette palette) => ThemeData(
  brightness: palette.dark ? Brightness.dark : Brightness.light,
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.transparent,
  extensions: [palette],
  colorScheme: palette.dark
      ? ColorScheme.dark(
          primary: palette.accent,
          surface: palette.background,
          onSurface: palette.text,
        )
      : ColorScheme.light(
          primary: palette.accent,
          surface: palette.background,
          onSurface: palette.text,
        ),
  textTheme: TextTheme(
    bodyMedium: TextStyle(
      fontSize: 13,
      color: palette.text,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      color: palette.muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      color: palette.muted,
      letterSpacing: 0.5,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: palette.raised,
    textStyle: TextStyle(fontSize: 13, color: palette.text),
  ),
  dialogTheme: DialogThemeData(backgroundColor: palette.raised),
  tooltipTheme: TooltipThemeData(
    waitDuration: const Duration(milliseconds: 500),
    textStyle: TextStyle(fontSize: 11, color: palette.text),
    decoration: BoxDecoration(
      color: palette.raised,
      borderRadius: BorderRadius.circular(6),
      boxShadow: palette.lift,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
  ),
  dividerColor: palette.faint,
  splashFactory: NoSplash.splashFactory,
  hoverColor: palette.hover,
  highlightColor: Colors.transparent,
  scrollbarTheme: ScrollbarThemeData(
    thickness: const WidgetStatePropertyAll(4),
    crossAxisMargin: 2,
    mainAxisMargin: 4,
    radius: const Radius.circular(2),
    thumbColor: WidgetStatePropertyAll(palette.faint),
  ),
);
