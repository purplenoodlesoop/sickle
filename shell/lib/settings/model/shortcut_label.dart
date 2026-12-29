import "package:shell/bridge/sidebar.g.dart";

extension ShortcutLabel on ShortcutView {
  String get label {
    final key = this.key;
    if (key == null) {
      return "None";
    }
    final parts = [
      if (control) "⌃",
      if (option) "⌥",
      if (shift) "⇧",
      if (command) "⌘",
      switch (key) {
        "ArrowLeft" => "←",
        "ArrowRight" => "→",
        "ArrowUp" => "↑",
        "ArrowDown" => "↓",
        "Enter" => "↩",
        _ => key.toUpperCase(),
      },
    ];
    return parts.join();
  }
}
