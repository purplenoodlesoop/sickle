import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "site_answers.freezed.dart";
part "site_answers.g.dart";

enum CaptureKind {
  camera,
  microphone,
  cameraAndMicrophone,
  location,
  notifications,
}

extension CaptureWords on CaptureKind {
  String get title => switch (this) {
    CaptureKind.camera => "Camera",
    CaptureKind.microphone => "Microphone",
    CaptureKind.cameraAndMicrophone => "Camera and microphone",
    CaptureKind.location => "Location",
    CaptureKind.notifications => "Notifications",
  };

  String get wording => switch (this) {
    CaptureKind.camera => "use your camera",
    CaptureKind.microphone => "use your microphone",
    CaptureKind.cameraAndMicrophone => "use your camera and microphone",
    CaptureKind.location => "see your location",
    CaptureKind.notifications => "show notifications",
  };
}

@freezed
abstract class CaptureAnswer with _$CaptureAnswer {
  const factory CaptureAnswer({
    required String host,
    required CaptureKind kind,
    required bool granted,
  }) = _CaptureAnswer;

  factory CaptureAnswer.fromJson(Map<String, Object?> json) =>
      _$CaptureAnswerFromJson(json);
}

@freezed
abstract class SiteAnswers with _$SiteAnswers {
  const SiteAnswers._();

  const factory SiteAnswers({
    @Default(IListConst([])) IList<CaptureAnswer> capture,
    @Default(IListConst([])) IList<String> appLinks,
    @Default(IMapConst({})) IMap<String, double> zoom,
  }) = _SiteAnswers;

  factory SiteAnswers.fromJson(Map<String, Object?> json) =>
      _$SiteAnswersFromJson(json);

  static const none = SiteAnswers();

  bool? captureAnswer({required String host, required CaptureKind kind}) {
    final exact = capture
        .where((a) => a.host == host && a.kind == kind)
        .firstOrNull;
    if (exact != null) {
      return exact.granted;
    }
    if (kind != CaptureKind.camera && kind != CaptureKind.microphone) {
      return null;
    }
    return capture
        .where(
          (a) => a.host == host && a.kind == CaptureKind.cameraAndMicrophone,
        )
        .firstOrNull
        ?.granted;
  }

  SiteAnswers answering({
    required String host,
    required CaptureKind kind,
    required bool granted,
  }) => copyWith(
    capture: forgetting(
      host: host,
      kind: kind,
    ).capture.add(CaptureAnswer(host: host, kind: kind, granted: granted)),
  );

  SiteAnswers forgetting({required String host, required CaptureKind kind}) =>
      copyWith(
        capture: capture.removeWhere((a) => a.host == host && a.kind == kind),
      );

  static String appLinkKey({required String host, required String scheme}) =>
      "${host.toLowerCase()} ${scheme.toLowerCase()}";

  bool allowsAppLink({required String host, required String scheme}) =>
      appLinks.contains(appLinkKey(host: host, scheme: scheme));

  SiteAnswers allowingAppLink({required String host, required String scheme}) {
    final key = appLinkKey(host: host, scheme: scheme);
    return appLinks.contains(key)
        ? this
        : copyWith(appLinks: appLinks.add(key));
  }

  double zoomFor(String host) => zoom[host] ?? 1;

  SiteAnswers zooming(String host, double level) => copyWith(
    zoom: (level - 1).abs() < 0.001 ? zoom.remove(host) : zoom.add(host, level),
  );
}
