import "dart:convert";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/blocking/content_rule.dart";
import "package:sickle_core/src/blocking/filter_line.dart";

class ContentRules {
  const ContentRules._();

  static const maximumPerList = 150000;
  static const converterVersion = 6;

  static ConvertedRules convert(Iterable<String> texts) {
    final blocks = <ContentRule>[];
    final cosmetic = <ContentRule>[];
    final exceptions = <ContentRule>[];
    final exempt = <String, List<String>>{};
    for (final text in texts) {
      for (final raw in const LineSplitter().convert(text)) {
        final line = raw.trim();
        if (line.isEmpty || line.startsWith("!") || line.startsWith("[")) {
          continue;
        }
        final exception = FilterLine.cosmeticException(line);
        final hide = exception == null ? FilterLine.cosmeticRule(line) : null;
        if (exception != null) {
          exempt
              .putIfAbsent(exception.selector, () => [])
              .addAll(exception.domains);
        } else if (hide != null) {
          cosmetic.add(hide);
        } else if (line.startsWith("@@")) {
          final rule = FilterLine.networkRule(
            line.substring(2),
            action: "ignore-previous-rules",
          );
          if (rule != null) {
            exceptions.add(rule);
          }
        } else {
          final rule = FilterLine.networkRule(line, action: "block");
          if (rule != null) {
            blocks.add(rule);
          }
        }
      }
    }
    return ConvertedRules(
      blocks: blocks.lock,
      cosmetic: cosmetic
          .map((rule) => FilterLine.exempting(rule, exempt))
          .nonNulls
          .toIList(),
      exceptions: exceptions.lock,
    );
  }

  static IList<IList<ContentRule>> chunked(IList<ContentRule> rules) => [
    for (var start = 0; start < rules.length; start += maximumPerList)
      rules.sublist(start, (start + maximumPerList).clamp(0, rules.length)),
  ].lock;

  static IList<IList<ContentRule>> networkChunks(ConvertedRules rules) {
    final exceptions = rules.exceptions.take(maximumPerList ~/ 2).toIList();
    final room = maximumPerList - exceptions.length;
    if (rules.blocks.isEmpty) {
      return exceptions.isEmpty ? const IListConst([]) : IList([exceptions]);
    }
    return [
      for (var start = 0; start < rules.blocks.length; start += room)
        rules.blocks
            .sublist(start, (start + room).clamp(0, rules.blocks.length))
            .addAll(exceptions),
    ].lock;
  }

  static IList<IList<ContentRule>> cosmeticChunks(ConvertedRules rules) =>
      chunked(rules.cosmetic);

  static String json(IList<ContentRule> rules) =>
      jsonEncode(rules.map((rule) => rule.toJson()).toList());
}
