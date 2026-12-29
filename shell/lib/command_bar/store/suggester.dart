import "dart:convert";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

abstract interface class Suggester {
  Future<IList<String>> suggest(String query);
}

final class GoogleSuggester implements Suggester {
  GoogleSuggester() : _client = HttpClient()..connectionTimeout = timeout;

  static const timeout = Duration(seconds: 4);

  final HttpClient _client;

  void close() => _client.close(force: true);

  @override
  Future<IList<String>> suggest(String query) async {
    try {
      final request = await _client.getUrl(
        Uri.https("suggestqueries.google.com", "/complete/search", {
          "client": "firefox",
          "ie": "utf-8",
          "oe": "utf-8",
          "q": query,
        }),
      );
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join();
      return suggestions(body, query);
    } on Object catch (_) {
      return const IListConst([]);
    }
  }
}

/// The phrases in an OpenSearch suggestion reply, `[query, [phrases], ...]`;
/// Google adds descriptions and metadata after the phrases, which are ignored.
IList<String> suggestions(String body, String query, {int shown = 4}) {
  if (jsonDecode(body) case [_, final List<Object?> phrases, ...]) {
    return phrases
        .whereType<String>()
        .where((phrase) => phrase.toLowerCase() != query.toLowerCase())
        .take(shown)
        .toIList();
  }
  return const IListConst([]);
}

final suggester = Store<Suggester>.accum((ctx) {
  final client = GoogleSuggester();
  ctx.on(ctx.dispose).run((_) => client.close());
  return client;
});
