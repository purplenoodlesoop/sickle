import "package:pigeon/pigeon.dart";

@ConfigurePigeon(
  PigeonOptions(
    dartOut: "lib/mobile/bridge/page.g.dart",
    kotlinOut:
        "../android/app/src/main/kotlin/app/sickle/Page.g.kt",
    kotlinOptions: KotlinOptions(package: "app.sickle"),
  ),
)
class PageSpec {
  PageSpec({required this.id, required this.url, required this.private});

  String id;
  String url;
  bool private;
}

class Launch {
  Launch({required this.url, this.sourceApp});

  String url;
  String? sourceApp;
}

class PageState {
  PageState({
    required this.id,
    required this.loading,
    required this.canGoBack,
    required this.canGoForward,
    required this.audible,
    required this.desktop,
    required this.secure,
    required this.typed,
    required this.capturing,
    this.mediaTitle,
  });

  String id;
  bool loading;
  bool canGoBack;
  bool canGoForward;
  bool audible;
  bool desktop;
  bool secure;

  /// Something was typed on it that is not sent.
  bool typed;

  /// It uses the camera or the microphone.
  bool capturing;
  String? mediaTitle;
}

enum PromptKind {
  alert,
  confirm,
  text,
  auth,
  choice,
  multiple,
  color,
  leave,
  repost,
  permission,
}

class PromptChoice {
  PromptChoice({
    required this.id,
    required this.label,
    required this.selected,
    required this.disabled,
    required this.group,
  });

  String id;
  String label;
  bool selected;
  bool disabled;
  bool group;
}

class Prompt {
  Prompt({
    required this.tab,
    required this.host,
    required this.kind,
    required this.choices,
    required this.passwordOnly,
    this.title,
    this.message,
    this.value,
    this.user,
  });

  String tab;
  String host;
  PromptKind kind;
  List<PromptChoice> choices;
  bool passwordOnly;
  String? title;
  String? message;
  String? value;
  String? user;
}

class PromptAnswer {
  PromptAnswer({
    required this.confirmed,
    required this.chosen,
    this.value,
    this.user,
    this.password,
  });

  bool confirmed;
  List<String> chosen;
  String? value;
  String? user;
  String? password;
}

class Found {
  Found({required this.current, required this.total});

  int current;
  int total;
}

@HostApi()
abstract class PageHost {
  String profileDirectory();

  void show(List<PageSpec> pages, String? shown);

  /// Of the pages of all other tabs nothing is kept.
  void keepOnly(List<String> tabs);

  void navigate(String tab, String url);

  void recreate(String tab);

  void goBack(String tab);

  void goForward(String tab);

  void reload(String tab);

  void cover(bool full);

  void peek(String? url, double top);

  void claimDefault();

  void media(String tab, String action);

  void share(String url, String title);

  void download(String url);

  void slide(double dx);

  Launch? takeLaunch();

  @async
  Found find(String tab, String query, bool backwards, bool matchCase);

  void findClear(String tab);

  void desktop(String tab, bool on);

  void blocking(bool on);

  void clearData(String? host);

  String? blockerSettings();

  String deviceName();

  /// Whether this copy is signed with the key of the releases: Android takes no
  /// update from another.
  bool updatable();

  /// Whether Sickle may install its update. Android's settings are shown first
  /// where they say no, and it answers when the person is back from them.
  @async
  bool allowInstalls();

  @async
  String? scanCode();
}

@FlutterApi()
abstract class PageEvents {
  void navigated(String tab, String url, String title);

  void titled(String tab, String title);

  void visited(String url, String title);

  void changed(PageState state);

  void opened(String tab, String url, String from);

  void closed(String tab);

  @async
  bool back();

  @async
  bool linked(String tab, String url, String from);

  void peeked(String url, String title);

  void external(String url, String? sourceApp);

  /// A new activity took over the running engine, with a new page view that
  /// shows nothing yet, and perhaps a link it was opened with.
  void attached();

  void pressed(String tab, String? link, String? image, String? title);

  void snapshot(String tab, String path);

  /// Whether Sickle waits for what the person does in a screen of another app that it opened itself.
  void elsewhere(bool waits);

  void painted(String tab);

  void iconsFound(String tab, List<String> icons, String page);

  @async
  PromptAnswer prompt(Prompt prompt);

  @async
  bool allow(String tab, String host, String kind);
}
