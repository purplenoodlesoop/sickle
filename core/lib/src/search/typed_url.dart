extension TypedUrl on String {
  static const _schemes = {"http", "https", "file"};

  String? get guessedUrl {
    if (contains(" ")) {
      return null;
    }
    final parsed = Uri.tryParse(this);
    if (parsed != null && _schemes.contains(parsed.scheme)) {
      return this;
    }
    if (this == "localhost" ||
        startsWith("localhost:") ||
        startsWith("127.0.0.1")) {
      return "http://$this";
    }
    final host = split("/").first;
    if (!host.contains(".") || host.startsWith(".") || host.endsWith(".")) {
      return null;
    }
    return "https://$this";
  }
}
