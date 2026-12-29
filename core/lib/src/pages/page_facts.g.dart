// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_facts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PageFacts _$PageFactsFromJson(Map<String, dynamic> json) => _PageFacts(
  loading: json['loading'] as bool? ?? false,
  audible: json['audible'] as bool? ?? false,
  mediaTitle: json['mediaTitle'] as String?,
  muted: json['muted'] as bool? ?? false,
  hasVideo: json['hasVideo'] as bool? ?? false,
  canGoBack: json['canGoBack'] as bool? ?? false,
  canGoForward: json['canGoForward'] as bool? ?? false,
  translated: json['translated'] as bool? ?? false,
  typed: json['typed'] as bool? ?? false,
  capturing: json['capturing'] as bool? ?? false,
);

Map<String, dynamic> _$PageFactsToJson(_PageFacts instance) =>
    <String, dynamic>{
      'loading': instance.loading,
      'audible': instance.audible,
      'mediaTitle': ?instance.mediaTitle,
      'muted': instance.muted,
      'hasVideo': instance.hasVideo,
      'canGoBack': instance.canGoBack,
      'canGoForward': instance.canGoForward,
      'translated': instance.translated,
      'typed': instance.typed,
      'capturing': instance.capturing,
    };

_NativeFacts _$NativeFactsFromJson(Map<String, dynamic> json) => _NativeFacts(
  pages: json['pages'] == null
      ? const IMapConst({})
      : IMap<String, PageFacts>.fromJson(
          json['pages'] as Map<String, dynamic>,
          (value) => value as String,
          (value) => PageFacts.fromJson(value as Map<String, dynamic>),
        ),
  icons: json['icons'] == null
      ? const IMapConst({})
      : IMap<String, String>.fromJson(
          json['icons'] as Map<String, dynamic>,
          (value) => value as String,
          (value) => value as String,
        ),
  playing: json['playing'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['playing'], (value) => value as String),
  blockingProblem: json['blockingProblem'] as String?,
  systemDark: json['systemDark'] as bool? ?? true,
);

Map<String, dynamic> _$NativeFactsToJson(
  _NativeFacts instance,
) => <String, dynamic>{
  'pages': instance.pages.toJson((value) => value, (value) => value.toJson()),
  'icons': instance.icons.toJson((value) => value, (value) => value),
  'playing': instance.playing.toJson((value) => value),
  'blockingProblem': ?instance.blockingProblem,
  'systemDark': instance.systemDark,
};
