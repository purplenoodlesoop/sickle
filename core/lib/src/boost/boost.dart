import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/rules/glob.dart";

part "boost.freezed.dart";
part "boost.g.dart";

enum BoostScheme { auto, dark, light }

@freezed
abstract class Boost with _$Boost {
  const Boost._();

  const factory Boost({
    required String id,
    @Default("Boost") String name,
    @Default(IListConst([])) IList<String> patterns,
    @Default(true) bool enabled,
    @Default(BoostScheme.auto) BoostScheme colorScheme,
    String? font,
    @Default(IListConst([])) IList<String> zaps,
    @Default(false) bool allowScriptsOnSensitive,
  }) = _Boost;

  factory Boost.fromJson(Map<String, Object?> json) => _$BoostFromJson(json);

  bool matches(String url) =>
      enabled && patterns.any((pattern) => Glob.matches(pattern, url));

  static String patternForSite(String url) {
    final host = Uri.tryParse(url)?.host ?? "";
    return host.isEmpty ? url : "*://$host/*";
  }
}

@freezed
abstract class BoostFiles with _$BoostFiles {
  const BoostFiles._();

  const factory BoostFiles({
    required Boost manifest,
    @Default("") String css,
    @Default("") String script,
  }) = _BoostFiles;

  factory BoostFiles.forSite(String url, {required String id}) => BoostFiles(
    manifest: Boost(
      id: id,
      name: Uri.tryParse(url)?.host ?? url,
      patterns: IList([Boost.patternForSite(url)]),
    ),
  );

  factory BoostFiles.fromJson(Map<String, Object?> json) =>
      _$BoostFilesFromJson(json);

  static const _darkRoot =
      ":root { color-scheme: dark; filter: invert(1) hue-rotate(180deg);"
      " background: #fff; }";

  static const _darkMedia =
      'img, video, canvas, picture, [style*="background-image"]'
      " { filter: invert(1) hue-rotate(180deg); }";

  bool get isEmpty =>
      css.isEmpty &&
      script.isEmpty &&
      manifest.zaps.isEmpty &&
      manifest.font == null &&
      manifest.colorScheme == BoostScheme.auto;

  String get generatedCSS {
    final font = manifest.font;
    return [
      if (manifest.zaps.isNotEmpty)
        "${manifest.zaps.join(", ")} { display: none !important; }",
      if (font != null && font.isNotEmpty)
        '*, *::before, *::after { font-family: "$font" !important; }',
      ...switch (manifest.colorScheme) {
        BoostScheme.dark => [_darkRoot, _darkMedia],
        BoostScheme.light => [":root { color-scheme: light; }"],
        BoostScheme.auto => const <String>[],
      },
      css,
    ].where((part) => part.isNotEmpty).join("\n");
  }
}
