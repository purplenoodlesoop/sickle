// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tab.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Tab _$TabFromJson(Map<String, dynamic> json) => _Tab(
  id: json['id'] as String,
  url: json['url'] as String,
  createdAt: const SwiftDate().fromJson(json['createdAt'] as String),
  activatedAt: const SwiftDate().fromJson(json['activatedAt'] as String),
  title: json['title'] as String? ?? "",
  customTitle: json['customTitle'] as String?,
  emoji: json['emoji'] as String?,
  home: json['home'] as String?,
  scrollY: (json['scrollY'] as num?)?.toDouble() ?? 0,
  iconUrl: json['iconUrl'] as String?,
);

Map<String, dynamic> _$TabToJson(_Tab instance) => <String, dynamic>{
  'id': instance.id,
  'url': instance.url,
  'createdAt': const SwiftDate().toJson(instance.createdAt),
  'activatedAt': const SwiftDate().toJson(instance.activatedAt),
  'title': instance.title,
  'customTitle': ?instance.customTitle,
  'emoji': ?instance.emoji,
  'home': ?instance.home,
  'scrollY': instance.scrollY,
  'iconUrl': ?instance.iconUrl,
};
