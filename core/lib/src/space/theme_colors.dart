import "dart:math" as math;

import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/space/space_theme.dart";

part "theme_colors.freezed.dart";

@freezed
abstract class Hsl with _$Hsl {
  const factory Hsl(double hue, double saturation, double lightness) = _Hsl;
}

@freezed
abstract class Rgb with _$Rgb {
  const Rgb._();

  const factory Rgb(double red, double green, double blue) = _Rgb;

  factory Rgb.fromHsl(Hsl hsl) {
    final chroma = (1 - (2 * hsl.lightness - 1).abs()) * hsl.saturation;
    final sector = (hsl.hue / 60) % 6;
    final second = chroma * (1 - ((sector % 2) - 1).abs());
    final parts = switch (sector.truncate()) {
      0 => [chroma, second, 0.0],
      1 => [second, chroma, 0.0],
      2 => [0.0, chroma, second],
      3 => [0.0, second, chroma],
      4 => [second, 0.0, chroma],
      _ => [chroma, 0.0, second],
    };
    final lift = hsl.lightness - chroma / 2;
    return Rgb(parts[0] + lift, parts[1] + lift, parts[2] + lift);
  }

  static const black = Rgb(0, 0, 0);

  Hsl get hsl {
    final high = math.max(red, math.max(green, blue));
    final low = math.min(red, math.min(green, blue));
    final delta = high - low;
    final lightness = (high + low) / 2;
    if (delta <= 0) {
      return Hsl(0, 0, lightness);
    }
    final saturation = delta / (1 - (2 * lightness - 1).abs());
    final hue = high == red
        ? ((green - blue) / delta).remainder(6)
        : high == green
        ? (blue - red) / delta + 2
        : (red - green) / delta + 4;
    return Hsl((hue * 60 + 360).remainder(360), saturation, lightness);
  }

  Rgb get quantised => Rgb(_channel(red), _channel(green), _channel(blue));

  String get hex => "#${[red, green, blue].map(_hexByte).join()}";

  static String _hexByte(double value) =>
      _byte(value).toRadixString(16).padLeft(2, "0").toUpperCase();

  Rgb towards(Rgb other, double amount) => Rgb(
    red + (other.red - red) * amount,
    green + (other.green - green) * amount,
    blue + (other.blue - blue) * amount,
  );

  static int _byte(double value) => (value.clamp(0, 1) * 255).round();

  static double _channel(double value) => _byte(value) / 255;
}

extension ThemeColors on SpaceTheme {
  static const _fallback = Rgb(0.608, 0.549, 1);

  double get glow => math.max(0, math.min(vibrance, 1) - 0.5) * 2;

  double get tintStrength =>
      vibrance <= 0.5 ? 0.7 * math.max(vibrance, 0) : 0.35 + glow * 0.5;

  Rgb? get rgb {
    final hex = base.trim().replaceFirst("#", "");
    final value = hex.length == 6 ? int.tryParse(hex, radix: 16) : null;
    if (value == null) {
      return null;
    }
    return Rgb(
      ((value >> 16) & 0xFF) / 255,
      ((value >> 8) & 0xFF) / 255,
      (value & 0xFF) / 255,
    );
  }

  static Rgb background(SpaceTheme? theme, {required bool dark}) {
    if (theme == SpaceTheme.incognito) {
      return Rgb.black;
    }
    final chosen = theme ?? SpaceTheme.standard;
    final floor = dark ? 0.08 : 0.96;
    final mix = chosen.tint.clamp(0, 1) * chosen.tintStrength;
    return Rgb(
      floor,
      floor,
      floor,
    ).towards(chosen.rgb ?? _fallback, mix).quantised;
  }

  static Rgb backgroundEnd(SpaceTheme? theme, {required bool dark}) {
    final chosen = theme ?? SpaceTheme.standard;
    final top = background(chosen, dark: dark);
    final base = chosen.rgb;
    if (!chosen.gradient || base == null) {
      return top;
    }
    final hsl = base.hsl;
    final deep = Rgb.fromHsl(
      Hsl(
        hsl.hue,
        math.max(hsl.saturation, chosen.glow),
        dark ? 0.22 + chosen.glow * 0.3 : 0.86 - chosen.glow * 0.2,
      ),
    );
    final amount = chosen.intensity.clamp(0, 1) * (0.8 + chosen.glow * 0.2);
    return top.towards(deep, amount).quantised;
  }

  static bool dark(SpaceTheme? theme, {required bool systemDark}) =>
      switch (theme?.appearance ?? ThemeAppearance.dark) {
        ThemeAppearance.dark => true,
        ThemeAppearance.light => false,
        ThemeAppearance.system => systemDark,
      };
}
