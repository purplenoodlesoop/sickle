// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Split _$SplitFromJson(Map<String, dynamic> json) => _Split(
  id: json['id'] as String,
  panes: IList<Tab>.fromJson(
    json['panes'],
    (value) => Tab.fromJson(value as Map<String, dynamic>),
  ),
  layout:
      $enumDecodeNullable(_$SplitLayoutEnumMap, json['layout']) ??
      SplitLayout.row,
  focused: json['focused'] as String?,
  fractions: json['fractions'] == null
      ? const IListConst([])
      : IList<double>.fromJson(
          json['fractions'],
          (value) => (value as num).toDouble(),
        ),
);

Map<String, dynamic> _$SplitToJson(_Split instance) => <String, dynamic>{
  'id': instance.id,
  'panes': instance.panes.toJson((value) => value.toJson()),
  'layout': _$SplitLayoutEnumMap[instance.layout]!,
  'focused': ?instance.focused,
  'fractions': instance.fractions.toJson((value) => value),
};

const _$SplitLayoutEnumMap = {SplitLayout.row: 'row', SplitLayout.grid: 'grid'};
