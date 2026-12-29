// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payload<T> _$PayloadFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => _Payload<T>(fromJsonT(json['_0']));

Map<String, dynamic> _$PayloadToJson<T>(
  _Payload<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{'_0': ?toJsonT(instance.value)};
