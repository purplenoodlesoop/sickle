import "package:freezed_annotation/freezed_annotation.dart";

part "palette_seed.freezed.dart";

@freezed
abstract class PaletteSeed with _$PaletteSeed {
  const factory PaletteSeed({
    required String base,
    required String background,
    required String backgroundEnd,
    required bool dark,
    @Default(false) bool contrast,
  }) = _PaletteSeed;
}
