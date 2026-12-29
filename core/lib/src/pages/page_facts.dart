import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "page_facts.freezed.dart";
part "page_facts.g.dart";

@freezed
abstract class PageFacts with _$PageFacts {
  const factory PageFacts({
    @Default(false) bool loading,
    @Default(false) bool audible,
    String? mediaTitle,
    @Default(false) bool muted,
    @Default(false) bool hasVideo,
    @Default(false) bool canGoBack,
    @Default(false) bool canGoForward,
    @Default(false) bool translated,
    @Default(false) bool typed,
    @Default(false) bool capturing,
  }) = _PageFacts;

  factory PageFacts.fromJson(Map<String, Object?> json) =>
      _$PageFactsFromJson(json);
}

@freezed
abstract class NativeFacts with _$NativeFacts {
  const factory NativeFacts({
    @Default(IMapConst({})) IMap<String, PageFacts> pages,
    @Default(IMapConst({})) IMap<String, String> icons,
    @Default(IListConst([])) IList<String> playing,
    String? blockingProblem,
    @Default(true) bool systemDark,
  }) = _NativeFacts;

  factory NativeFacts.fromJson(Map<String, Object?> json) =>
      _$NativeFactsFromJson(json);

  static const none = NativeFacts();
}

final factsReported = Event<NativeFacts>();

final nativeFacts = Store<NativeFacts>.accum((ctx) {
  ctx.on(factsReported).set((facts) => facts);
  return NativeFacts.none;
});
