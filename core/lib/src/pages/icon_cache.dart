import "dart:io";

class IconCache {
  IconCache(this.directory);

  final Directory directory;

  static const _timeout = Duration(seconds: 8);

  static String _name(String url) {
    var hash = 0xcbf29ce484222325;
    for (final unit in url.codeUnits) {
      hash = ((hash ^ unit) * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    return hash.toUnsigned(64).toRadixString(16);
  }

  File fileOf(String url) => File("${directory.path}/${_name(url)}");

  String? pathOf(String url) {
    final file = fileOf(url);
    return file.existsSync() ? file.path : null;
  }

  static List<String> candidates(Iterable<String> found, String page) {
    final origin = Uri.tryParse(page);
    final ranked = [...found]..sort((a, b) => _rank(a).compareTo(_rank(b)));
    return [
      ...ranked.where((url) => !url.toLowerCase().contains(".svg")),
      if (origin != null && origin.hasScheme)
        "${origin.scheme}://${origin.authority}/favicon.ico",
    ];
  }

  static int _rank(String url) {
    final lower = url.toLowerCase();
    return lower.contains("apple-touch")
        ? 0
        : lower.endsWith(".png")
        ? 1
        : lower.endsWith(".ico")
        ? 3
        : 2;
  }

  Future<String?> fetch(Iterable<String> candidates) async {
    for (final url in candidates) {
      if (pathOf(url) != null) {
        return url;
      }
      if (await _download(url)) {
        return url;
      }
    }
    return null;
  }

  Future<bool> _download(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.isScheme("https") && !uri.isScheme("http")) {
      return false;
    }
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(uri).timeout(_timeout);
      final response = await request.close().timeout(_timeout);
      final type = response.headers.contentType?.primaryType;
      if (response.statusCode != 200 || type == "text") {
        await response.drain<void>();
        return false;
      }
      final bytes = await response
          .fold<List<int>>([], (all, chunk) => all..addAll(chunk))
          .timeout(_timeout);
      if (bytes.length < 16) {
        return false;
      }
      await directory.create(recursive: true);
      await fileOf(url).writeAsBytes(bytes);
      return true;
    } on Object catch (_) {
      return false;
    } finally {
      client.close();
    }
  }
}
