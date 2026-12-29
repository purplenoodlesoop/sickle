import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/rules/glob.dart";
import "package:sickle_core/src/space/space.dart";

part "rule.freezed.dart";
part "rule.g.dart";

@freezed
abstract class RuleMatch with _$RuleMatch {
  const RuleMatch._();

  const factory RuleMatch({
    String? domain,
    String? pattern,
    String? sourceApp,
  }) = _RuleMatch;

  bool matches(String url, {String? sourceApp}) {
    final domain = this.domain;
    final pattern = this.pattern;
    final app = this.sourceApp;
    final checks = [
      if (domain != null && domain.isNotEmpty)
        () =>
            _under(Uri.tryParse(url)?.host.toLowerCase(), domain.toLowerCase()),
      if (pattern != null && pattern.isNotEmpty)
        () => Glob.matches(pattern, url),
      if (app != null && app.isNotEmpty)
        () => sourceApp != null && sourceApp.toLowerCase() == app.toLowerCase(),
    ];
    return checks.isNotEmpty && checks.every((check) => check());
  }

  static bool _under(String? host, String domain) =>
      host != null &&
      host.isNotEmpty &&
      (host == domain || host.endsWith(".$domain"));

  factory RuleMatch.fromJson(Map<String, Object?> json) =>
      _$RuleMatchFromJson(json);
}

@freezed
abstract class RuleTarget with _$RuleTarget {
  const factory RuleTarget({
    required String space,
    required Tier tier,
    required bool littleWindow,
    String? folder,
  }) = _RuleTarget;

  factory RuleTarget.fromJson(Map<String, Object?> json) =>
      _$RuleTargetFromJson(json);
}

@freezed
abstract class Rule with _$Rule {
  const factory Rule({
    required String id,
    required RuleMatch match,
    required RuleTarget target,
  }) = _Rule;

  factory Rule.fromJson(Map<String, Object?> json) => _$RuleFromJson(json);
}

extension Rules on IList<Rule> {
  Rule? route(String url, {String? sourceApp}) => where(
    (rule) => rule.match.matches(url, sourceApp: sourceApp),
  ).firstOrNull;

  IList<Rule> saving(Rule rule) {
    final index = indexWhere((r) => r.id == rule.id);
    return index < 0 ? add(rule) : replace(index, rule);
  }

  IList<Rule> moving(String id, {required int to}) {
    final from = indexWhere((r) => r.id == id);
    if (from < 0) {
      return this;
    }
    final rest = removeAt(from);
    return rest.insert(to.clamp(0, rest.length), this[from]);
  }
}
