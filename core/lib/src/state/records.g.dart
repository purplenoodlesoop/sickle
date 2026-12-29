// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'records.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ArchivedTab _$ArchivedTabFromJson(Map<String, dynamic> json) => _ArchivedTab(
  tab: Tab.fromJson(json['tab'] as Map<String, dynamic>),
  space: json['space'] as String,
  archivedAt: const SwiftDate().fromJson(json['archivedAt'] as String),
);

Map<String, dynamic> _$ArchivedTabToJson(_ArchivedTab instance) =>
    <String, dynamic>{
      'tab': instance.tab.toJson(),
      'space': instance.space,
      'archivedAt': const SwiftDate().toJson(instance.archivedAt),
    };

_HistoryEntry _$HistoryEntryFromJson(Map<String, dynamic> json) =>
    _HistoryEntry(
      url: json['url'] as String,
      title: json['title'] as String,
      visitedAt: const SwiftDate().fromJson(json['visitedAt'] as String),
      visits: (json['visits'] as num).toInt(),
    );

Map<String, dynamic> _$HistoryEntryToJson(_HistoryEntry instance) =>
    <String, dynamic>{
      'url': instance.url,
      'title': instance.title,
      'visitedAt': const SwiftDate().toJson(instance.visitedAt),
      'visits': instance.visits,
    };

_Session _$SessionFromJson(Map<String, dynamic> json) => _Session(
  openSpaces: json['openSpaces'] == null
      ? const IListConst([])
      : IList<String>.fromJson(json['openSpaces'], (value) => value as String),
  activeSpace: json['activeSpace'] as String?,
);

Map<String, dynamic> _$SessionToJson(_Session instance) => <String, dynamic>{
  'openSpaces': instance.openSpaces.toJson((value) => value),
  'activeSpace': ?instance.activeSpace,
};

_KeyCombo _$KeyComboFromJson(Map<String, dynamic> json) => _KeyCombo(
  key: json['key'] as String,
  command: json['command'] as bool? ?? false,
  option: json['option'] as bool? ?? false,
  shift: json['shift'] as bool? ?? false,
  control: json['control'] as bool? ?? false,
);

Map<String, dynamic> _$KeyComboToJson(_KeyCombo instance) => <String, dynamic>{
  'key': instance.key,
  'command': instance.command,
  'option': instance.option,
  'shift': instance.shift,
  'control': instance.control,
};
