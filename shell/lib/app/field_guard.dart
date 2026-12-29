import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/settings/store/shortcuts.dart";

class FieldGuard extends StatelessWidget {
  const FieldGuard({required this.child, super.key, this.bindings});

  final Widget child;
  final Iterable<ShortcutView>? bindings;

  static const rowActions = {
    "pinTab",
    "favoriteTab",
    "renameTab",
    "copyLink",
    "copyLinkMarkdown",
    "resetHome",
    "archiveTab",
    "duplicateTab",
    "back",
    "forward",
    "reload",
    "hardReload",
    "translate",
    "showOriginal",
  };

  static String keyName(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowLeft => "ArrowLeft",
    LogicalKeyboardKey.arrowRight => "ArrowRight",
    LogicalKeyboardKey.arrowUp => "ArrowUp",
    LogicalKeyboardKey.arrowDown => "ArrowDown",
    LogicalKeyboardKey.enter => "Enter",
    LogicalKeyboardKey.tab => "Tab",
    LogicalKeyboardKey.escape => "Escape",
    LogicalKeyboardKey.space => "Space",
    _ => key.keyLabel.toLowerCase(),
  };

  static bool matches(ShortcutView binding, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    return binding.key == keyName(event.logicalKey) &&
        binding.command == keyboard.isMetaPressed &&
        binding.option == keyboard.isAltPressed &&
        binding.shift == keyboard.isShiftPressed &&
        binding.control == keyboard.isControlPressed;
  }

  static bool get editing {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  static bool guards(Iterable<ShortcutView> bindings, KeyEvent event) {
    if (event is KeyUpEvent || !editing) {
      return false;
    }
    return bindings.any(
      (binding) =>
          rowActions.contains(binding.action) && matches(binding, event),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bindings = this.bindings ?? context.state(shortcuts).toList();
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => guards(bindings, event)
          ? KeyEventResult.handled
          : KeyEventResult.ignored,
      child: child,
    );
  }
}
