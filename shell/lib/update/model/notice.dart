import "package:freezed_annotation/freezed_annotation.dart";

part "notice.freezed.dart";

@freezed
sealed class Notice with _$Notice {
  const factory Notice.none() = NoNotice;
  const factory Notice.available() = UpdateAvailable;
  const factory Notice.asking({required String loss}) = UpdateAsking;
  const factory Notice.fetching({required double progress}) = UpdateFetching;
  const factory Notice.installing() = UpdateInstalling;
  const factory Notice.failed({required String reason}) = UpdateFailed;
}
