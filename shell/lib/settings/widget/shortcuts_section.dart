import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/settings/model/shortcut_label.dart";
import "package:shell/settings/store/shortcuts.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:sickle_core/sickle_core.dart" show CommandCatalog;

class ShortcutsSection extends StatelessWidget {
  const ShortcutsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bindings = context.state(shortcuts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("SHORTCUTS"),
        Text(
          "Click a shortcut, then press the new keys. "
          "Backspace clears it.",
          style: TextStyle(fontSize: 11, color: context.palette.muted),
        ),
        const SizedBox(height: 6),
        for (final binding in bindings) _ShortcutRow(binding: binding),
      ],
    );
  }
}

class _ShortcutRow extends StatefulWidget {
  const _ShortcutRow({required this.binding});

  final ShortcutView binding;

  @override
  State<_ShortcutRow> createState() => _ShortcutRowState();
}

class _ShortcutRowState extends State<_ShortcutRow> {
  final _focus = FocusNode();

  ShortcutView get binding => widget.binding;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = context.state(recording) == binding.action;
    if (active && !_focus.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focus.requestFocus();
        }
      });
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              binding.title ?? const CommandCatalog().title(binding.action),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Focus(
            focusNode: _focus,
            onKeyEvent: active
                ? (node, event) => _record(context, event)
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => Caffeine.of(
                context,
              ).fire(recordingStarted, active ? null : binding.action),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: active
                      ? context.palette.accent.withValues(alpha: 0.3)
                      : context.palette.raised,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  active ? "Press keys…" : binding.label,
                  style: TextStyle(fontSize: 12, color: context.palette.text),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  KeyEventResult _record(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final scope = Caffeine.of(context);
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      scope.fire(recordingStarted, null);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      shortcutBound(scope, Binding(action: binding.action));
      return KeyEventResult.handled;
    }
    final name = _keyName(key, event.character);
    if (name == null) {
      return KeyEventResult.ignored;
    }
    final pressed = HardwareKeyboard.instance;
    shortcutBound(
      scope,
      Binding(
        action: binding.action,
        key: name,
        command: pressed.isMetaPressed,
        option: pressed.isAltPressed,
        shift: pressed.isShiftPressed,
        control: pressed.isControlPressed,
      ),
    );
    return KeyEventResult.handled;
  }

  String? _keyName(LogicalKeyboardKey key, String? character) {
    if (key == LogicalKeyboardKey.arrowLeft) {
      return "ArrowLeft";
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      return "ArrowRight";
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      return "ArrowUp";
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      return "ArrowDown";
    }
    if (key == LogicalKeyboardKey.enter) {
      return "Enter";
    }
    if (key == LogicalKeyboardKey.tab) {
      return "Tab";
    }
    final label = key.keyLabel.toLowerCase();
    if (label.length == 1) {
      return label;
    }
    return character?.toLowerCase();
  }
}
