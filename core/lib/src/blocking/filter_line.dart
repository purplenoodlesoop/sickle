import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/blocking/content_rule.dart";

class FilterLine {
  const FilterLine._();

  static const _banned = [
    "{",
    "}",
    "|",
    r"\d",
    r"\w",
    r"\s",
    r"\b",
    r"\B",
    "(?",
    r"\1",
    r"\2",
  ];

  static const _unsupportedSelectors = [
    ":-abp-",
    ":has(",
    ":style(",
    ":matches-css",
    ":xpath(",
  ];

  static const _resourceTypes = {
    "script": "script",
    "image": "image",
    "stylesheet": "style-sheet",
    "font": "font",
    "media": "media",
    "xmlhttprequest": "fetch",
    "xhr": "fetch",
    "subdocument": "document",
    "ping": "ping",
    "websocket": "websocket",
    "other": "raw",
  };

  static bool supported(String regex) => !_banned.any(regex.contains);

  static ({String selector, List<String> domains})? cosmeticException(
    String line,
  ) {
    final at = line.indexOf("#@#");
    if (at < 0) {
      return null;
    }
    final selector = line.substring(at + 3);
    final domains = line
        .substring(0, at)
        .split(",")
        .where((d) => d.isNotEmpty && !d.startsWith("~"))
        .map((d) => "*$d")
        .toList();
    return selector.isEmpty || domains.isEmpty
        ? null
        : (selector: selector, domains: domains);
  }

  static ContentRule? exempting(
    ContentRule rule,
    Map<String, List<String>> exempt,
  ) {
    final selector = rule.action.selector;
    final domains = selector == null ? null : exempt[selector];
    if (domains == null) {
      return rule;
    }
    final included = rule.trigger.ifDomain;
    if (included != null) {
      final kept = included
          .where(
            (entry) => !domains.any(
              (d) => d == entry || d.endsWith(".${entry.substring(1)}"),
            ),
          )
          .toIList();
      return kept.isEmpty
          ? null
          : rule.copyWith(trigger: rule.trigger.copyWith(ifDomain: kept));
    }
    final unless = {...?rule.trigger.unlessDomain, ...domains}.toList()..sort();
    return rule.copyWith(
      trigger: rule.trigger.copyWith(unlessDomain: unless.lock),
    );
  }

  static ContentRule? cosmeticRule(String line) {
    final at = line.indexOf("##");
    if (at < 0) {
      return null;
    }
    final domains = line.substring(0, at);
    final selector = line.substring(at + 2);
    if (selector.isEmpty || _unsupportedSelectors.any(selector.contains)) {
      return null;
    }
    final trigger = domains.isEmpty
        ? const ContentTrigger(urlFilter: ".*")
        : _withDomains(const ContentTrigger(urlFilter: ".*"), domains, ",");
    return trigger == null
        ? null
        : ContentRule(
            trigger: trigger,
            action: ContentAction(type: "css-display-none", selector: selector),
          );
  }

  static ContentTrigger? _withDomains(
    ContentTrigger trigger,
    String list,
    String separator,
  ) {
    final parts = list.split(separator).where((d) => d.isNotEmpty);
    final included = parts
        .where((d) => !d.startsWith("~"))
        .map((d) => "*$d")
        .toIList();
    final excluded = parts
        .where((d) => d.startsWith("~"))
        .map((d) => "*${d.substring(1)}")
        .toIList();
    if (included.isNotEmpty && excluded.isNotEmpty) {
      return null;
    }
    return trigger.copyWith(
      ifDomain: included.isEmpty ? trigger.ifDomain : included,
      unlessDomain: excluded.isEmpty ? trigger.unlessDomain : excluded,
    );
  }

  static ContentRule? networkRule(String line, {required String action}) {
    if (line.contains("#")) {
      return null;
    }
    final dollar = line.indexOf(r"$");
    final pattern = dollar < 0 ? line : line.substring(0, dollar);
    final trigger = dollar < 0
        ? const ContentTrigger(urlFilter: "")
        : _withOptions(line.substring(dollar + 1));
    final filter = urlFilter(pattern);
    if (trigger == null || filter == null) {
      return null;
    }
    return ContentRule(
      trigger: trigger.copyWith(urlFilter: filter),
      action: ContentAction(type: action),
    );
  }

  static ContentTrigger? _withOptions(String options) {
    var trigger = const ContentTrigger(urlFilter: "");
    final types = <String>[];
    for (final option in options.split(",").where((o) => o.isNotEmpty)) {
      final type = _resourceTypes[option];
      if (type != null) {
        types.add(type);
      } else if (option == "third-party") {
        trigger = trigger.copyWith(loadType: IList(const ["third-party"]));
      } else if (option == "~third-party" || option == "first-party") {
        trigger = trigger.copyWith(loadType: IList(const ["first-party"]));
      } else if (option.startsWith("domain=")) {
        final withDomains = _withDomains(trigger, option.substring(7), "|");
        if (withDomains == null) {
          return null;
        }
        trigger = withDomains;
      } else if (!option.startsWith("~")) {
        return null;
      }
    }
    return types.isEmpty ? trigger : trigger.copyWith(resourceType: types.lock);
  }

  static String? urlFilter(String pattern) {
    if (pattern.startsWith("/") &&
        pattern.endsWith("/") &&
        pattern.length > 2) {
      final regex = pattern.substring(1, pattern.length - 1);
      return supported(regex) ? regex : null;
    }
    var filter = pattern;
    var prefix = "";
    var suffix = "";
    if (filter.startsWith("||")) {
      prefix = r"^[^:]+://+([^:/]+\.)?";
      filter = filter.substring(2);
    } else if (filter.startsWith("|")) {
      prefix = "^";
      filter = filter.substring(1);
    }
    if (filter.endsWith("|")) {
      suffix = r"$";
      filter = filter.substring(0, filter.length - 1);
    }
    if (filter.isEmpty) {
      return null;
    }
    final escaped = filter
        .split("")
        .map(
          (c) => switch (c) {
            "*" => ".*",
            "^" => "[^a-zA-Z0-9_.%-]",
            "." ||
            "+" ||
            "?" ||
            r"$" ||
            "{" ||
            "}" ||
            "(" ||
            ")" ||
            "[" ||
            "]" ||
            "|" ||
            r"\" ||
            "/" => "\\$c",
            _ => c,
          },
        )
        .join();
    return "$prefix$escaped$suffix";
  }
}
