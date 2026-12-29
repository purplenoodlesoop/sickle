import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/sidebar/store/rename.dart";

class RenameField extends StatefulWidget {
  const RenameField({required this.initial, required this.onCommit, super.key});

  final String initial;
  final Future<void> Function(String name) onCommit;

  @override
  State<RenameField> createState() => _RenameFieldState();
}

class _RenameFieldState extends State<RenameField> {
  late final TextEditingController _controller;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
    _focus.addListener(_focusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
        _selectAll();
      }
    });
  }

  void _focusChanged() {
    if (_focus.hasFocus) {
      _selectAll();
    } else {
      _commit();
    }
  }

  void _selectAll() {
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() {
    unawaited(widget.onCommit(_controller.text));
    renameEnded(Caffeine.of(context));
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    style: TextStyle(fontSize: 13, color: context.palette.text),
    decoration: const InputDecoration(
      isDense: true,
      border: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    ),
    onSubmitted: (_) => _commit(),
    onTapOutside: (_) => _commit(),
  );
}
