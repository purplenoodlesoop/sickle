import "dart:convert";

class SwiftJson {
  const SwiftJson._();

  static String encode(Object? value) {
    final out = StringBuffer();
    _write(out, value, 0);
    return out.toString();
  }

  static void _write(StringBuffer out, Object? value, int depth) {
    final inner = "  " * (depth + 1);
    final outer = "  " * depth;
    switch (value) {
      case final Map<String, Object?> map when map.isEmpty:
        out.write("{\n\n$outer}");
      case final Map<String, Object?> map:
        final keys = map.keys.toList()..sort(_byCodeUnits);
        out.write("{\n");
        for (final (index, key) in keys.indexed) {
          out.write("$inner${jsonEncode(key)} : ");
          _write(out, map[key], depth + 1);
          out.write(index == keys.length - 1 ? "\n" : ",\n");
        }
        out.write("$outer}");
      case final List<Object?> list when list.isEmpty:
        out.write("[\n\n$outer]");
      case final List<Object?> list:
        out.write("[\n");
        for (final (index, item) in list.indexed) {
          out.write(inner);
          _write(out, item, depth + 1);
          out.write(index == list.length - 1 ? "\n" : ",\n");
        }
        out.write("$outer]");
      case final double number when number == number.truncateToDouble():
        out.write(number.toInt());
      case _:
        out.write(jsonEncode(value));
    }
  }

  static int _byCodeUnits(String a, String b) => a.compareTo(b);
}
