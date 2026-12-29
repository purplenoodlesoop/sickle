
import "package:pigeon/pigeon.dart";

@ConfigurePigeon(
  PigeonOptions(
    dartOut: "lib/bridge/sidebar.g.dart",
    swiftOut: "../macos/Sickle/Bridge/Sidebar.g.swift",
    swiftOptions: SwiftOptions(),
  ),
)
enum TierKind { favorites, pinned, today }

enum ResultKind { url, search, suggestion, tab, archived, history, space, action }

enum DownloadState { running, paused, done, failed }

class TabView {
  String id;
  String url;
  String title;
  String? emoji;
  String? faviconUrl;
  bool live;
  bool loading;
  bool selected;
  bool hasHome;
  bool awayFromHome;
  bool localhost;
  bool audible;
  String? mediaTitle;
  bool muted;
  bool hasVideo;
  bool autoplayAllowed;
  bool pictureInPicture;
  bool blocking;
  bool canGoBack;
  bool canGoForward;
  bool translated;
  int activatedAtMillis;
}

class ItemView {
  TabView? tab;
  String? folderId;
  String? folderName;
  bool? folderCollapsed;
  String? splitId;
  String? splitLayout;
  String? splitFocused;
  List<TabView>? splitPanes;
  bool? splitSelected;
  String? parentFolderId;
  int depth;
  int index;
}

class SpaceSummary {
  String id;
  String name;
  String icon;
  bool open;
  bool archived;
}

class ArchivedView {
  String id;
  String url;
  String title;
  String? faviconUrl;
  int archivedAtMillis;
}

class DownloadView {
  String id;
  String name;
  double progress;
  DownloadState state;
}

class FolderOption {
  String id;
  String name;
}

class RuleView {
  String id;
  String? domain;
  String? pattern;
  String? sourceApp;
  String spaceId;
  String tier;
  String? folderId;
  bool littleWindow;
}

class BoostView {
  String id;
  String name;
  List<String> patterns;
  bool enabled;
  String colorScheme;
  String? font;
  List<String> zaps;
  bool allowScriptsOnSensitive;
  String css;
  String script;
  bool matchesCurrent;
}

class ExtensionView {
  String id;
  String name;
  String version;
  bool enabled;
  bool hasOptions;
  bool hasAction;
  String? iconPath;
  String badge;
  String? error;
}

class SpaceView {
  String spaceId;
  String spaceName;
  String spaceIcon;
  String archiveAfter;
  String peek;
  String themeBase;
  bool themeCustom;
  bool themeGradient;
  double themeIntensity;
  double themeTint;
  double themeVibrance;
  bool themeContrast;
  double themeGrain;
  String themeAppearance;
  String themeBackground;
  String themeBackgroundEnd;
  bool isPrivate;
  String externalLinks;
  bool rulesWithinSpace;
  bool blockingPaused;
  String? blockingProblem;
  List<FolderOption> folders;
  double sidebarWidth;
}

class ThemeEdit {
  String base;
  bool gradient;
  double intensity;
  double tint;
  double vibrance;
  bool contrast;
  double grain;
  String appearance;
}

class TiersView {
  String spaceId;
  List<TabView> favorites;
  List<ItemView> pinned;
  List<ItemView> today;
  TabView? selected;
}

class CommandResult {
  String id;
  ResultKind kind;
  String title;
  String? subtitle;
}

class PermissionView {
  String host;
  String kind;
  String title;
  bool granted;
}

class ShortcutView {
  String action;
  String? title;
  String? key;
  bool command;
  bool option;
  bool shift;
  bool control;
}

@FlutterApi()
abstract class SidebarClient {
  @async
  void windowShows(String spaceId);
  void renderDownloads(List<DownloadView> downloads);
  void renderExtensions(List<ExtensionView> extensions);
  void closePanel();
  void focusRename(String tabId);
  void toggleArchive();
  void toggleSettings();
  void toggleBoosts();
  void boostsChanged();
}

@FlutterApi()
abstract class OverlayClient {
  @async
  void showsSpace(String spaceId);
  void previewTab(String? tabId, double x, double y);
  void openCommandBar(String? query, bool standalone, int generation);
  void openMenu(String kind, String id, double x, double y, int generation);
  void switcherStep(int step, int generation);
  void switcherCommit();
  void switcherClose();
  void dismiss();
  @async
  void settle();
}

@HostApi()
abstract class SidebarHost {
  void selectTab(String id);
  void hoverTab(String? id, double top);
  void selectionShown(double top, double height);
  void tabMenu(String id, double top);
  void folderMenu(String id, double top);
  void splitMenu(String id, double top);
  void goBack();
  void goForward();
  void reload();
  void dragWindow();
  void openCommandBar(String? query);
  void overlayDone(int generation);
  void panelShown(bool shown, bool wide);
  void preconnect(String resultId, String query);
  void openUrl(String url, bool select);
  void closeTab(String id);
  void pinTab(String id);
  void unpinTab(String id);
  void favoriteTab(String id);
  void unfavoriteTab(String id);
  void renameTab(String id, String? name);
  void beginRename(String id);
  void setEmoji(String id, String? emoji);
  void resetHome(String id);
  void setHome(String id);
  void moveTab(String id, TierKind tier, String? folderId, int index);
  void moveTabToSpace(String id, String spaceId);
  void createFolder(String name, String? parentFolderId, int index);
  void renameFolder(String id, String name);
  void toggleFolder(String id);
  void deleteFolder(String id);
  void moveFolder(String id, String? parentFolderId, int index);
  void switchSpace(String id);
  void duplicateTab(String id);
  void haptic(String kind);
  @async
  void createSpace(String name);
  void renameSpace(String id, String name);
  void setSpaceIcon(String id, String icon);
  void reorderSpaces(List<String> ids);
  void archiveSpace(String id);
  void restoreSpace(String id);
  void setArchiveAfter(String interval);
  void setSidebarWidth(double width);
  void splitTabs(String id, String withId);
  void addToSplit(String splitId, String tabId);
  void popPane(String tabId);
  void focusPane(String tabId);
  void setSplitLayout(String splitId, String layout);
  void folderToSplit(String folderId);
  void splitToFolder(String splitId);
  void restoreArchived(String id);
  void removeArchived(String id);
  void trace(String label);
  void run(String resultId, String query);
  @async
  Uint8List? preview(String tabId);
  void copyTabs(List<String> tabIds, String format);
  void copyFolder(String folderId, String format);
  void downloadAction(String id, String action);
  void mediaAction(String tabId, String action);
  void setAutoplay(String tabId, bool allowed);
  void setPictureInPicture(String tabId, bool enabled);
  void setBlocking(String tabId, bool enabled);
  void setBlockingPaused(bool paused);
  List<PermissionView> sitePermissions();
  void setSitePermission(String host, String kind, bool granted);
  void forgetSitePermission(String host, String kind);
  String customRules();
  void setCustomRules(String text);
  void refreshFilters();
  void translatePage(String tabId);
  void showOriginal(String tabId);
  List<RuleView> rules();
  void saveRule(RuleView rule);
  void deleteRule(String id);
  void moveRule(String id, int index);
  void setPeek(String scope);
  void resetTheme();
  void setTheme(ThemeEdit theme);
  void exportTheme();
  void importTheme();
  void setExternalLinks(String target);
  void setRulesWithinSpace(bool enabled);
  List<BoostView> boosts();
  BoostView? newBoostForCurrentSite();
  void saveBoost(BoostView boost);
  void deleteBoost(String id);
  void startZapPicker();
  void exportBoost(String id);
  @async
  bool importBoost(String url);
  void extensionAction(
    String id,
    double x,
    double y,
    double width,
    double height,
  );
  @async
  String? installExtension(String link);
  void installExtensionFile();
  void setExtensionEnabled(String id, bool enabled);
  void removeExtension(String id);
  void openExtensionOptions(String id);
  void toggleExtensionOnSite(String id);
  @async
  String checkExtensionUpdates();
  List<ShortcutView> shortcuts();
  void bindShortcut(
    String action,
    String? key,
    bool command,
    bool option,
    bool shift,
    bool control,
  );
}

class CoreChange {
  CoreChange({required this.concern, required this.json});
  String concern;
  String json;
}

@FlutterApi()
abstract class CoreEvents {
  void openProfile(String directory);
  void facts(String json);
  void send(int sequence, String event);

  /// Sent whenever it changes.
  void stands(WindowStanding standing);
  @async
  void flush();
}

/// What a restart would cost now, and whether somebody would see it.
class WindowStanding {
  WindowStanding({
    required this.watched,
    required this.busy,
    required this.downloads,
    required this.privateWindows,
    required this.littleWindows,
    required this.typedPages,
    required this.capturingPages,
  });
  bool watched;
  bool busy;
  int downloads;
  int privateWindows;
  int littleWindows;
  int typedPages;
  int capturingPages;
}

@HostApi()
abstract class CoreHost {
  void ready();
  void update(int sequence, List<CoreChange> changes);
  void navigate(String tab, String url);
  void recreate(String tab);
  void reblock(String? tab);
  void framesJanked(String line);
  WindowStanding standing();
}
