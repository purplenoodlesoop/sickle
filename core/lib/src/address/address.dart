extension type const Address(String text) {
  static const home = "https://www.google.com/";

  String? get url {
    if (text.contains(" ")) {
      return null;
    }
    final parsed = Uri.tryParse(text);
    if (parsed != null &&
        const {"http", "https", "file"}.contains(parsed.scheme)) {
      return text;
    }
    if (text == "localhost" ||
        text.startsWith("localhost:") ||
        text.startsWith("127.0.0.1")) {
      return "http://$text";
    }
    final host = text.split("/").first;
    if (!host.contains(".") || host.startsWith(".") || host.endsWith(".")) {
      return null;
    }
    return "https://$text";
  }

  String get search =>
      Uri.https("www.google.com", "/search", {"q": text}).toString();

  String get resolved {
    final trimmed = Address(text.trim());
    return trimmed.url ?? trimmed.search;
  }
}
