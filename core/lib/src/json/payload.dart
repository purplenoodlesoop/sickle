import "package:freezed_annotation/freezed_annotation.dart";

part "payload.freezed.dart";
part "payload.g.dart";

@Freezed(genericArgumentFactories: true)
abstract class Payload<T> with _$Payload<T> {
  const factory Payload(@JsonKey(name: "_0") T value) = _Payload<T>;

  factory Payload.fromJson(
    Map<String, Object?> json,
    T Function(Object?) fromJsonT,
  ) => _$PayloadFromJson(json, fromJsonT);
}
