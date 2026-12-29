// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_theme.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SpaceTheme _$SpaceThemeFromJson(Map<String, dynamic> json) => _SpaceTheme(
  base: json['base'] as String? ?? "#9B8CFF",
  gradient: json['gradient'] as bool? ?? false,
  intensity: (json['intensity'] as num?)?.toDouble() ?? 0.5,
  tint: (json['tint'] as num?)?.toDouble() ?? 0.5,
  vibrance: (json['vibrance'] as num?)?.toDouble() ?? 0.5,
  contrast: json['contrast'] as bool? ?? false,
  grain: (json['grain'] as num?)?.toDouble() ?? 0,
  appearance:
      $enumDecodeNullable(_$ThemeAppearanceEnumMap, json['appearance']) ??
      ThemeAppearance.dark,
);

Map<String, dynamic> _$SpaceThemeToJson(_SpaceTheme instance) =>
    <String, dynamic>{
      'base': instance.base,
      'gradient': instance.gradient,
      'intensity': instance.intensity,
      'tint': instance.tint,
      'vibrance': instance.vibrance,
      'contrast': instance.contrast,
      'grain': instance.grain,
      'appearance': _$ThemeAppearanceEnumMap[instance.appearance]!,
    };

const _$ThemeAppearanceEnumMap = {
  ThemeAppearance.system: 'system',
  ThemeAppearance.dark: 'dark',
  ThemeAppearance.light: 'light',
};
