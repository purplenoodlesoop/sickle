import "package:freezed_annotation/freezed_annotation.dart";

part "space_theme.freezed.dart";
part "space_theme.g.dart";

enum ThemeAppearance { system, dark, light }

@freezed
abstract class SpaceTheme with _$SpaceTheme {
  const factory SpaceTheme({
    @Default("#9B8CFF") String base,
    @Default(false) bool gradient,
    @Default(0.5) double intensity,
    @Default(0.5) double tint,
    @Default(0.5) double vibrance,
    @Default(false) bool contrast,
    @Default(0) double grain,
    @Default(ThemeAppearance.dark) ThemeAppearance appearance,
  }) = _SpaceTheme;

  factory SpaceTheme.fromJson(Map<String, Object?> json) =>
      _$SpaceThemeFromJson(json);

  static const standard = SpaceTheme();

  static const incognito = SpaceTheme(base: "#000000", intensity: 0, tint: 0);
}
