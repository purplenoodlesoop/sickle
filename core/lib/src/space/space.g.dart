// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Space _$SpaceFromJson(Map<String, dynamic> json) => _Space(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String? ?? "circle",
  archiveAfter:
      $enumDecodeNullable(_$ArchiveIntervalEnumMap, json['archiveAfter']) ??
      ArchiveInterval.day,
  pinned: json['pinned'] == null
      ? const IListConst([])
      : IList<Item>.fromJson(
          json['pinned'],
          (value) => Item.fromJson(value as Map<String, dynamic>),
        ),
  today: json['today'] == null
      ? const IListConst([])
      : const TodayItems().fromJson(json['today'] as List),
  selected: json['selected'] as String?,
  sidebarWidth: (json['sidebarWidth'] as num?)?.toDouble(),
  archived: json['archived'] as bool? ?? false,
  peek:
      $enumDecodeNullable(_$PeekScopeEnumMap, json['peek']) ?? PeekScope.pinned,
  theme: json['theme'] == null
      ? null
      : SpaceTheme.fromJson(json['theme'] as Map<String, dynamic>),
  isPrivate: json['private'] as bool? ?? false,
);

Map<String, dynamic> _$SpaceToJson(_Space instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'icon': instance.icon,
  'archiveAfter': _$ArchiveIntervalEnumMap[instance.archiveAfter]!,
  'pinned': instance.pinned.toJson((value) => value.toJson()),
  'today': const TodayItems().toJson(instance.today),
  'selected': ?instance.selected,
  'sidebarWidth': ?instance.sidebarWidth,
  'archived': instance.archived,
  'peek': _$PeekScopeEnumMap[instance.peek]!,
  'theme': ?instance.theme?.toJson(),
  'private': instance.isPrivate,
};

const _$ArchiveIntervalEnumMap = {
  ArchiveInterval.twelveHours: 'twelveHours',
  ArchiveInterval.day: 'day',
  ArchiveInterval.week: 'week',
  ArchiveInterval.month: 'month',
  ArchiveInterval.never: 'never',
};

const _$PeekScopeEnumMap = {
  PeekScope.pinned: 'pinned',
  PeekScope.all: 'all',
  PeekScope.off: 'off',
};
