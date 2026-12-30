import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/settings/settings.dart";
import "package:sickle_core/src/settings/site_answers.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/space/space_theme.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/strain.dart";

final tabArchived = Event<({String id, DateTime at})>();
final tabRestored = Event<({String id, DateTime at})>();
final archivedRemoved = Event<String>();
final minuteTicked =
    Event<
      ({
        DateTime at,
        ISet<String> live,
        ISet<String> playing,
        ISet<String> holding,
        bool constrained,
        Strain strain,
      })
    >();

final spaceCreated = Event<Space>();
final spaceRenamed = Event<({String id, String name})>();
final spaceIconSet = Event<({String id, String icon})>();
final spacesReordered = Event<IList<String>>();
final spaceArchived = Event<String>();
final spaceRestored = Event<String>();
final archiveIntervalSet = Event<({String id, ArchiveInterval interval})>();
final sidebarWidthSet = Event<({String id, double? width})>();
final peekSet = Event<({String id, PeekScope scope})>();
final themeSet = Event<({String id, SpaceTheme? theme})>();
final spaceShown = Event<String>();
final spaceHidden = Event<String>();
final spaceActivated = Event<String>();
final spaceReplaced = Event<({String id, String by})>();
final spaceRemoved = Event<String>();

final pageVisited = Event<({String url, String title, DateTime at})>();
final historyCleared = Event<void>();

final settingsReplaced = Event<Settings>();
final shortcutBound = Event<({String action, KeyCombo? combo})>();
final externalLinksSet = Event<ExternalLinkTarget>();
final rulesWithinSpaceSet = Event<bool>();
final autoplaySet = Event<({String host, bool allowed})>();
final pictureInPictureSet = Event<({String host, bool enabled})>();
final blockingPausedSet = Event<bool>();
final blockingSet = Event<({String host, bool enabled})>();
final captureAnswered =
    Event<({String host, CaptureKind kind, bool granted})>();
final captureForgotten = Event<({String host, CaptureKind kind})>();
final appLinkAllowed = Event<({String host, String scheme})>();
final zoomSet = Event<({String host, double level})>();

final ruleSaved = Event<Rule>();
final ruleDeleted = Event<String>();
final ruleMoved = Event<({String id, int to})>();
