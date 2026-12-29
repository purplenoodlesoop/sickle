// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Settings _$SettingsFromJson(Map<String, dynamic> json) => _Settings(
  archiveRetentionDays: (json['archiveRetentionDays'] as num?)?.toInt() ?? 90,
  discardPinnedAfter:
      (json['discardPinnedAfter'] as num?)?.toDouble() ?? 12 * 3600,
  discardTodayAfter:
      (json['discardTodayAfter'] as num?)?.toDouble() ?? 2 * 3600,
  sidebarWidth: (json['sidebarWidth'] as num?)?.toDouble() ?? 260,
  historyLimit: (json['historyLimit'] as num?)?.toInt() ?? 20000,
  externalLinks:
      $enumDecodeNullable(_$ExternalLinkTargetEnumMap, json['externalLinks']) ??
      ExternalLinkTarget.littleWindow,
  rulesWithinSpace: json['rulesWithinSpace'] as bool? ?? false,
  autoplayAllowed: json['autoplayAllowed'] == null
      ? const IListConst([])
      : IList<String>.fromJson(
          json['autoplayAllowed'],
          (value) => value as String,
        ),
  pictureInPictureOff: json['pictureInPictureOff'] == null
      ? const IListConst([])
      : IList<String>.fromJson(
          json['pictureInPictureOff'],
          (value) => value as String,
        ),
  blockingPaused: json['blockingPaused'] as bool? ?? false,
  blockingOff: json['blockingOff'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['blockingOff'], (value) => value as String),
  sites: json['sites'] == null
      ? SiteAnswers.none
      : SiteAnswers.fromJson(json['sites'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SettingsToJson(_Settings instance) => <String, dynamic>{
  'archiveRetentionDays': instance.archiveRetentionDays,
  'discardPinnedAfter': instance.discardPinnedAfter,
  'discardTodayAfter': instance.discardTodayAfter,
  'sidebarWidth': instance.sidebarWidth,
  'historyLimit': instance.historyLimit,
  'externalLinks': _$ExternalLinkTargetEnumMap[instance.externalLinks]!,
  'rulesWithinSpace': instance.rulesWithinSpace,
  'autoplayAllowed': instance.autoplayAllowed.toJson((value) => value),
  'pictureInPictureOff': instance.pictureInPictureOff.toJson((value) => value),
  'blockingPaused': instance.blockingPaused,
  'blockingOff': instance.blockingOff.toJson((value) => value),
  'sites': instance.sites.toJson(),
};

const _$ExternalLinkTargetEnumMap = {
  ExternalLinkTarget.littleWindow: 'littleWindow',
  ExternalLinkTarget.mainWindow: 'mainWindow',
};
