import "package:freezed_annotation/freezed_annotation.dart";

part "standing.freezed.dart";

@freezed
abstract class Standing with _$Standing {
  const factory Standing({
    @Default(false) bool watched,
    @Default(false) bool busy,
    @Default(0) int downloads,
    @Default(0) int privateWindows,
    @Default(0) int privateTabs,
    @Default(0) int littleWindows,
    @Default(0) int typedPages,
    @Default(0) int capturingPages,
  }) = _Standing;

  const Standing._();

  List<int> get _costs => [
    downloads,
    privateWindows,
    privateTabs,
    littleWindows,
    typedPages,
    capturingPages,
  ];

  bool get free => !busy && within(const Standing());

  bool within(Standing agreed) =>
      _costs.indexed.every((cost) => cost.$2 <= agreed._costs[cost.$1]);

  String get loss {
    final parts = [
      if (downloads > 0) _some(downloads, "stops a download", "downloads"),
      if (privateWindows > 0)
        _some(privateWindows, "closes a private window", "private windows"),
      if (privateTabs > 0)
        _some(privateTabs, "closes a private tab", "private tabs"),
      if (littleWindows > 0)
        _some(littleWindows, "closes a Little window", "Little windows"),
      if (typedPages > 0) "loses what you typed on a page",
      if (capturingPages > 0) "ends a page’s use of the camera or microphone",
    ];
    return switch (parts) {
      [] => "",
      [final only] => "This $only.",
      [...final most, final last] => "This ${most.join(", ")} and $last.",
    };
  }

  static String _some(int count, String one, String many) =>
      count == 1 ? one : "${one.substring(0, one.indexOf(" "))} $count $many";
}
