import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "content_rule.freezed.dart";
part "content_rule.g.dart";

@freezed
abstract class ContentTrigger with _$ContentTrigger {
  const factory ContentTrigger({
    @JsonKey(name: "url-filter") required String urlFilter,
    @JsonKey(name: "url-filter-is-case-sensitive") bool? caseSensitive,
    @JsonKey(name: "resource-type") IList<String>? resourceType,
    @JsonKey(name: "load-type") IList<String>? loadType,
    @JsonKey(name: "if-domain") IList<String>? ifDomain,
    @JsonKey(name: "unless-domain") IList<String>? unlessDomain,
  }) = _ContentTrigger;

  factory ContentTrigger.fromJson(Map<String, Object?> json) =>
      _$ContentTriggerFromJson(json);
}

@freezed
abstract class ContentAction with _$ContentAction {
  const factory ContentAction({required String type, String? selector}) =
      _ContentAction;

  factory ContentAction.fromJson(Map<String, Object?> json) =>
      _$ContentActionFromJson(json);
}

@freezed
abstract class ContentRule with _$ContentRule {
  const factory ContentRule({
    required ContentTrigger trigger,
    required ContentAction action,
  }) = _ContentRule;

  factory ContentRule.fromJson(Map<String, Object?> json) =>
      _$ContentRuleFromJson(json);
}

@freezed
abstract class ConvertedRules with _$ConvertedRules {
  const ConvertedRules._();

  const factory ConvertedRules({
    @Default(IListConst([])) IList<ContentRule> blocks,
    @Default(IListConst([])) IList<ContentRule> cosmetic,
    @Default(IListConst([])) IList<ContentRule> exceptions,
  }) = _ConvertedRules;

  IList<ContentRule> get all => blocks.addAll(cosmetic).addAll(exceptions);
}
