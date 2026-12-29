import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/json/swift_date.dart";

part "tab.freezed.dart";
part "tab.g.dart";

@freezed
abstract class Tab with _$Tab {
  const Tab._();

  const factory Tab({
    required String id,
    required String url,
    @SwiftDate() required DateTime createdAt,
    @SwiftDate() required DateTime activatedAt,
    @Default("") String title,
    String? customTitle,
    String? emoji,
    String? home,
    @Default(0) double scrollY,
    String? iconUrl,
  }) = _Tab;

  factory Tab.opened({
    required String id,
    required String url,
    required DateTime at,
    String title = "",
  }) => Tab(id: id, url: url, title: title, createdAt: at, activatedAt: at);

  factory Tab.fromJson(Map<String, Object?> json) => _$TabFromJson(json);

  Uri? get uri => Uri.tryParse(url);

  String? get host {
    final host = uri?.host;
    return host == null || host.isEmpty ? null : host;
  }

  bool get isLocalhost {
    final host = this.host;
    return host != null &&
        (host == "localhost" ||
            host == "127.0.0.1" ||
            host == "::1" ||
            host.endsWith(".localhost"));
  }

  String get displayTitle {
    final custom = customTitle;
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    if (isLocalhost) {
      return _localhostTitle;
    }
    return title.isEmpty ? host ?? url : title;
  }

  String get _localhostTitle {
    final port = uri?.hasPort ?? false ? ":${uri?.port}" : "";
    if (title.isEmpty) {
      return "localhost$port";
    }
    return "$title · ${port.isEmpty ? "localhost" : port}";
  }

  bool get awayFromHome => home != null && home != url;

  Tab withIcon(String? url) => copyWith(iconUrl: url);

  Tab navigatedTo(String url, {required String title}) => copyWith(
    title: title.isEmpty && url == this.url ? this.title : title,
    url: url,
  );

  Tab titled(String title) => title.isEmpty ? this : copyWith(title: title);

  Tab renamed(String? name) {
    final trimmed = name?.trim() ?? "";
    return copyWith(customTitle: trimmed.isEmpty ? null : trimmed);
  }

  Tab withEmoji(String? emoji) =>
      copyWith(emoji: emoji == null || emoji.isEmpty ? null : emoji);

  Tab get pinned => copyWith(home: url);

  Tab get unpinned => copyWith(home: null);

  Tab get homeSetHere => copyWith(home: url);

  Tab activeAt(DateTime now) => copyWith(activatedAt: now);

  Tab scrolledTo(double y) => copyWith(scrollY: y);
}
