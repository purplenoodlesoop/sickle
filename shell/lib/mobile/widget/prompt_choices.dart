import "dart:async";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/store/prompts.dart";

class ChoiceSheet extends StatefulWidget {
  const ChoiceSheet({required this.prompt, super.key});

  final Prompt prompt;

  @override
  State<ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends State<ChoiceSheet> {
  late var _chosen = {
    for (final choice in widget.prompt.choices)
      if (choice.selected && !choice.group) choice.id,
  }.lock;

  bool get _multiple => widget.prompt.kind == PromptKind.multiple;

  void _tap(PromptChoice choice) {
    unawaited(HapticFeedback.selectionClick());
    if (!_multiple) {
      unawaited(
        Caffeine.of(context).answer(confirmed: true, chosen: [choice.id]),
      );
      return;
    }
    setState(() {
      _chosen = _chosen.contains(choice.id)
          ? _chosen.remove(choice.id)
          : _chosen.add(choice.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prompt = widget.prompt;
    return Material(
      color: palette.raised,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Grabber(),
              if (prompt.kind == PromptKind.color)
                _Swatches(current: prompt.value)
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      for (final choice in prompt.choices)
                        _Row(
                          choice: choice,
                          multiple: _multiple,
                          chosen: _chosen.contains(choice.id),
                          onTap: () => _tap(choice),
                        ),
                    ],
                  ),
                ),
              if (_multiple)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accent,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => unawaited(
                      Caffeine.of(
                        context,
                      ).answer(confirmed: true, chosen: _chosen.toList()),
                    ),
                    child: const Text("Done", style: TextStyle(fontSize: 16)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: context.palette.muted,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.choice,
    required this.multiple,
    required this.chosen,
    required this.onTap,
  });

  final PromptChoice choice;
  final bool multiple;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (choice.group) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
        child: Text(
          choice.label.toUpperCase(),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: palette.muted,
          ),
        ),
      );
    }
    final icon = multiple
        ? (chosen ? Icons.check_box : Icons.check_box_outline_blank)
        : (chosen ? Icons.radio_button_checked : Icons.radio_button_unchecked);
    return InkWell(
      onTap: choice.disabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: chosen ? palette.accent : palette.faint,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                choice.label,
                style: TextStyle(
                  fontSize: 17,
                  color: choice.disabled ? palette.faint : palette.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({required this.current});

  final String? current;

  static const colors = [
    "#000000",
    "#5f6368",
    "#9aa0a6",
    "#dadce0",
    "#ffffff",
    "#7b1fa2",
    "#d32f2f",
    "#f44336",
    "#ff9800",
    "#ffc107",
    "#ffeb3b",
    "#8bc34a",
    "#4caf50",
    "#009688",
    "#00bcd4",
    "#03a9f4",
    "#2196f3",
    "#3f51b5",
    "#673ab7",
    "#9c27b0",
    "#e91e63",
    "#795548",
    "#607d8b",
    "#ff5722",
  ];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
    child: Wrap(
      spacing: 14,
      runSpacing: 14,
      alignment: WrapAlignment.center,
      children: [
        for (final hex in colors)
          GestureDetector(
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(
                Caffeine.of(context).answer(confirmed: true, value: hex),
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Color(
                  int.parse(hex.substring(1), radix: 16) | 0xff000000,
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: hex == current?.toLowerCase()
                      ? context.palette.accent
                      : context.palette.faint,
                  width: hex == current?.toLowerCase() ? 3 : 1,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
