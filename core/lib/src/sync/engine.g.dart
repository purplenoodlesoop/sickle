// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engine.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Replica _$ReplicaFromJson(Map<String, dynamic> json) => _Replica(
  confirmed: json['confirmed'] == null
      ? Ledger.empty
      : Ledger.fromJson(json['confirmed'] as Map<String, dynamic>),
  pending: json['pending'] == null
      ? const IListConst([])
      : IList<Change>.fromJson(
          json['pending'],
          (value) => Change.fromJson(value as Map<String, dynamic>),
        ),
  sent: (json['sent'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ReplicaToJson(_Replica instance) => <String, dynamic>{
  'confirmed': instance.confirmed.toJson(),
  'pending': instance.pending.toJson((value) => value.toJson()),
  'sent': instance.sent,
};
