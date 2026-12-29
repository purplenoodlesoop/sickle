import "package:json_annotation/json_annotation.dart";

class SwiftDate implements JsonConverter<DateTime, String> {
  const SwiftDate();

  @override
  DateTime fromJson(String json) => DateTime.parse(json).toUtc();

  @override
  String toJson(DateTime date) {
    final utc = date.toUtc();
    final whole = DateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second,
    );
    return "${whole.toIso8601String().split(".").first}Z";
  }
}
