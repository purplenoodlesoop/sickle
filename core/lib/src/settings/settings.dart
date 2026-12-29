import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/settings/site_answers.dart";

part "settings.freezed.dart";
part "settings.g.dart";

enum ExternalLinkTarget { littleWindow, mainWindow }

@freezed
abstract class Settings with _$Settings {
  const Settings._();

  const factory Settings({
    @Default(90) int archiveRetentionDays,
    @Default(12 * 3600) double discardPinnedAfter,
    @Default(2 * 3600) double discardTodayAfter,
    @Default(260) double sidebarWidth,
    @Default(20000) int historyLimit,
    @Default(ExternalLinkTarget.littleWindow) ExternalLinkTarget externalLinks,
    @Default(false) bool rulesWithinSpace,
    @Default(IListConst([])) IList<String> autoplayAllowed,
    @Default(IListConst([])) IList<String> pictureInPictureOff,
    @Default(false) bool blockingPaused,
    @Default(IListConst([])) IList<String> blockingOff,
    @Default(SiteAnswers.none) SiteAnswers sites,
  }) = _Settings;

  factory Settings.fromJson(Map<String, Object?> json) =>
      _$SettingsFromJson(json);

  static const standard = Settings();

  Settings pausingBlocking({required bool paused}) =>
      copyWith(blockingPaused: paused);

  Settings blocking(String host, {required bool enabled}) =>
      copyWith(blockingOff: blockingOff.toggled(host, present: !enabled));

  bool blocks(String? host) =>
      !blockingPaused && !blockingOff.contains(host ?? "");

  Settings allowingAutoplay(String host, {required bool allowed}) => copyWith(
    autoplayAllowed: autoplayAllowed.toggled(host, present: allowed),
  );

  Settings pictureInPicture(String host, {required bool enabled}) => copyWith(
    pictureInPictureOff: pictureInPictureOff.toggled(host, present: !enabled),
  );

  Settings withExternalLinks(ExternalLinkTarget target) =>
      copyWith(externalLinks: target);

  Settings withRulesWithinSpace({required bool enabled}) =>
      copyWith(rulesWithinSpace: enabled);

  Settings withSites(SiteAnswers sites) => copyWith(sites: sites);
}

extension Hosts on IList<String> {
  IList<String> toggled(String host, {required bool present}) {
    final without = removeWhere((h) => h == host);
    return present ? without.add(host) : without;
  }
}
