import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/update/model/standing.dart";

part "consent.freezed.dart";

@freezed
sealed class Consent with _$Consent {
  const factory Consent.none() = NoConsent;
  const factory Consent.asked(Standing standing) = ConsentAsked;
  const factory Consent.given(Standing standing) = ConsentGiven;
}
