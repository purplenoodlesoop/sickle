// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Change _$ChangeFromJson(Map<String, dynamic> json) => _Change(
  id: json['id'] as String,
  key: json['key'] as String,
  base: (json['base'] as num).toInt(),
  value: json['value'],
);

Map<String, dynamic> _$ChangeToJson(_Change instance) => <String, dynamic>{
  'id': instance.id,
  'key': instance.key,
  'base': instance.base,
  'value': ?instance.value,
};

Present _$PresentFromJson(Map<String, dynamic> json) =>
    Present(json['value'], $type: json['runtimeType'] as String?);

Map<String, dynamic> _$PresentToJson(Present instance) => <String, dynamic>{
  'value': ?instance.value,
  'runtimeType': instance.$type,
};

Gone _$GoneFromJson(Map<String, dynamic> json) =>
    Gone((json['at'] as num).toInt(), $type: json['runtimeType'] as String?);

Map<String, dynamic> _$GoneToJson(Gone instance) => <String, dynamic>{
  'at': instance.at,
  'runtimeType': instance.$type,
};

_Ledger _$LedgerFromJson(Map<String, dynamic> json) => _Ledger(
  entries: json['entries'] == null
      ? const IMapConst({})
      : IMap<String, Mark>.fromJson(
          json['entries'] as Map<String, dynamic>,
          (value) => value as String,
          (value) => Mark.fromJson(value as Map<String, dynamic>),
        ),
  seq: (json['seq'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$LedgerToJson(_Ledger instance) => <String, dynamic>{
  'entries': instance.entries.toJson(
    (value) => value,
    (value) => value.toJson(),
  ),
  'seq': instance.seq,
};
