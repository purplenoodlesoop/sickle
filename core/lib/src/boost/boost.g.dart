// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'boost.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Boost _$BoostFromJson(Map<String, dynamic> json) => _Boost(
  id: json['id'] as String,
  name: json['name'] as String? ?? "Boost",
  patterns: json['patterns'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['patterns'], (value) => value as String),
  enabled: json['enabled'] as bool? ?? true,
  colorScheme:
      $enumDecodeNullable(_$BoostSchemeEnumMap, json['colorScheme']) ??
      BoostScheme.auto,
  font: json['font'] as String?,
  zaps: json['zaps'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['zaps'], (value) => value as String),
  allowScriptsOnSensitive: json['allowScriptsOnSensitive'] as bool? ?? false,
);

Map<String, dynamic> _$BoostToJson(_Boost instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'patterns': instance.patterns.toJson((value) => value),
  'enabled': instance.enabled,
  'colorScheme': _$BoostSchemeEnumMap[instance.colorScheme]!,
  'font': ?instance.font,
  'zaps': instance.zaps.toJson((value) => value),
  'allowScriptsOnSensitive': instance.allowScriptsOnSensitive,
};

const _$BoostSchemeEnumMap = {
  BoostScheme.auto: 'auto',
  BoostScheme.dark: 'dark',
  BoostScheme.light: 'light',
};

_BoostFiles _$BoostFilesFromJson(Map<String, dynamic> json) => _BoostFiles(
  manifest: Boost.fromJson(json['manifest'] as Map<String, dynamic>),
  css: json['css'] as String? ?? "",
  script: json['script'] as String? ?? "",
);

Map<String, dynamic> _$BoostFilesToJson(_BoostFiles instance) =>
    <String, dynamic>{
      'manifest': instance.manifest.toJson(),
      'css': instance.css,
      'script': instance.script,
    };
