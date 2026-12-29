// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_answers.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CaptureAnswer _$CaptureAnswerFromJson(Map<String, dynamic> json) =>
    _CaptureAnswer(
      host: json['host'] as String,
      kind: $enumDecode(_$CaptureKindEnumMap, json['kind']),
      granted: json['granted'] as bool,
    );

Map<String, dynamic> _$CaptureAnswerToJson(_CaptureAnswer instance) =>
    <String, dynamic>{
      'host': instance.host,
      'kind': _$CaptureKindEnumMap[instance.kind]!,
      'granted': instance.granted,
    };

const _$CaptureKindEnumMap = {
  CaptureKind.camera: 'camera',
  CaptureKind.microphone: 'microphone',
  CaptureKind.cameraAndMicrophone: 'cameraAndMicrophone',
  CaptureKind.location: 'location',
  CaptureKind.notifications: 'notifications',
};

_SiteAnswers _$SiteAnswersFromJson(Map<String, dynamic> json) => _SiteAnswers(
  capture: json['capture'] == null
      ? const IListConst([])
      : IList<CaptureAnswer>.fromJson(
          json['capture'],
          (value) => CaptureAnswer.fromJson(value as Map<String, dynamic>),
        ),
  appLinks: json['appLinks'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['appLinks'], (value) => value as String),
  zoom: json['zoom'] == null
      ? const IMapConst({})
      : IMap<String, double>.fromJson(
          json['zoom'] as Map<String, dynamic>,
          (value) => value as String,
          (value) => (value as num).toDouble(),
        ),
);

Map<String, dynamic> _$SiteAnswersToJson(_SiteAnswers instance) =>
    <String, dynamic>{
      'capture': instance.capture.toJson((value) => value.toJson()),
      'appLinks': instance.appLinks.toJson((value) => value),
      'zoom': instance.zoom.toJson((value) => value, (value) => value),
    };
