// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncProfile _$SyncProfileFromJson(Map<String, dynamic> json) => _SyncProfile(
  server: json['server'] as String,
  key: json['key'] as String,
  device: json['device'] as String,
  seed: json['seed'] as String,
  name: json['name'] as String,
  replica: json['replica'] == null
      ? Replica.empty
      : Replica.fromJson(json['replica'] as Map<String, dynamic>),
  compacted: (json['compacted'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SyncProfileToJson(_SyncProfile instance) =>
    <String, dynamic>{
      'server': instance.server,
      'key': instance.key,
      'device': instance.device,
      'seed': instance.seed,
      'name': instance.name,
      'replica': instance.replica.toJson(),
      'compacted': instance.compacted,
    };
