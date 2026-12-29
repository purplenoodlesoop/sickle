class Glob {
  const Glob._();

  static const _anyScheme = "[a-z][a-z0-9+.-]*";
  static const _hostCharacter = "[^/?#]";

  static bool matches(String pattern, String text) {
    final RegExp regex;
    try {
      regex = RegExp(regexSource(pattern), caseSensitive: false);
    } on FormatException {
      return false;
    }
    return regex.hasMatch(withPath(text));
  }

  static String withPath(String text) {
    final separator = text.indexOf("://");
    if (separator < 0) {
      return text;
    }
    final restStart = separator + 3;
    final rest = text.substring(restStart);
    if (rest.contains("/")) {
      return text;
    }
    final stops = [rest.indexOf("?"), rest.indexOf("#")].where((i) => i >= 0);
    final stop = stops.isEmpty
        ? text.length
        : restStart + stops.reduce((a, b) => a < b ? a : b);
    return "${text.substring(0, stop)}/${text.substring(stop)}";
  }

  static String regexSource(String pattern) {
    final trimmed = pattern.trim();
    if (trimmed == "*" || trimmed.isEmpty) {
      return r"^.*$";
    }
    final separator = trimmed.indexOf("://");
    final given = separator < 0 ? null : trimmed.substring(0, separator);
    final scheme = given == null || given == "*"
        ? _anyScheme
        : _escaped(given, "[^:/]*");
    final rest = separator < 0 ? trimmed : trimmed.substring(separator + 3);
    final slash = rest.indexOf("/");
    final host = slash < 0 ? rest : rest.substring(0, slash);
    final path = slash < 0 ? "" : rest.substring(slash);
    final hostSource = host == "*"
        ? "$_hostCharacter*"
        : host.startsWith("*.")
        ? "(?:$_hostCharacter*\\.)?${_escaped(host.substring(2), "$_hostCharacter*")}"
        : _escaped(host, "$_hostCharacter*");
    final pathSource = path.isEmpty ? "(?:[/?#].*)?" : _escaped(path, ".*");
    return "^$scheme://$hostSource$pathSource\$";
  }

  static String _escaped(String part, String wildcard) =>
      part.split("*").map(RegExp.escape).join(wildcard);
}
