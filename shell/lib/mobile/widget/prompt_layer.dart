import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/store/prompts.dart";
import "package:shell/mobile/widget/prompt_choices.dart";
import "package:shell/mobile/widget/prompt_fields.dart";
import "package:sickle_core/sickle_core.dart" as core;

class PromptLayer extends StatelessWidget {
  const PromptLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final prompt = context.state(shownPrompt);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: prompt == null
          ? const SizedBox.shrink()
          : _Layer(key: ObjectKey(prompt), prompt: prompt),
    );
  }
}

class _Layer extends StatelessWidget {
  const _Layer({required this.prompt, super.key});

  final Prompt prompt;

  @override
  Widget build(BuildContext context) {
    final scope = Caffeine.of(context);
    final sheet = switch (prompt.kind) {
      PromptKind.choice || PromptKind.multiple || PromptKind.color => true,
      _ => false,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => unawaited(scope.answer(confirmed: false)),
          child: const ColoredBox(color: Color(0x73000000)),
        ),
        AnimatedPadding(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Align(
            alignment: sheet ? Alignment.bottomCenter : Alignment.center,
            child: sheet
                ? ChoiceSheet(prompt: prompt)
                : PromptCard(child: _Dialog(prompt: prompt)),
          ),
        ),
      ],
    );
  }
}

class PromptCard extends StatelessWidget {
  const PromptCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Material(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(26),
        elevation: 12,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 16, 10),
          child: child,
        ),
      ),
    ),
  );
}

class _Dialog extends StatelessWidget {
  const _Dialog({required this.prompt});

  final Prompt prompt;

  String get _heading => switch (prompt.kind) {
    PromptKind.leave => "Leave this page?",
    PromptKind.repost => "Send the form again?",
    PromptKind.auth => "Sign in to ${prompt.host}",
    PromptKind.permission => "Allow ${_capture.title.toLowerCase()}?",
    _ => prompt.host.isEmpty ? "This page says" : prompt.host,
  };

  core.CaptureKind get _capture =>
      core.CaptureKind.values.byName(prompt.value ?? "camera");

  String? get _message => switch (prompt.kind) {
    PromptKind.leave => "Changes you made may not be saved.",
    PromptKind.repost =>
      "The page will send the information you entered again, repeating any "
          "action it took, such as a purchase.",
    PromptKind.permission => "${prompt.host} wants to ${_capture.wording}.",
    _ => prompt.message,
  };

  @override
  Widget build(BuildContext context) {
    final message = _message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(
            _heading,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: context.palette.text,
            ),
          ),
        ),
        if (message != null && message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: SingleChildScrollView(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: context.palette.muted,
                  ),
                ),
              ),
            ),
          ),
        switch (prompt.kind) {
          PromptKind.text => TextAnswer(prompt: prompt),
          PromptKind.auth => AuthAnswer(prompt: prompt),
          _ => _Buttons(prompt: prompt),
        },
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.prompt});

  final Prompt prompt;

  @override
  Widget build(BuildContext context) {
    final (yes, no) = switch (prompt.kind) {
      PromptKind.alert => ("OK", null),
      PromptKind.leave => ("Leave", "Stay"),
      PromptKind.repost => ("Send", "Cancel"),
      PromptKind.permission => ("Allow", "Don't allow"),
      PromptKind.confirm => (prompt.value ?? "OK", "Cancel"),
      _ => ("OK", "Cancel"),
    };
    return PromptButtons(
      yes: yes,
      no: no,
      onYes: () => Caffeine.of(context).answer(confirmed: true),
    );
  }
}

class PromptButtons extends StatelessWidget {
  const PromptButtons({
    required this.yes,
    required this.onYes,
    super.key,
    this.no,
  });

  final String yes;
  final String? no;
  final Future<void> Function() onYes;

  @override
  Widget build(BuildContext context) {
    final scope = Caffeine.of(context);
    final accent = context.palette.accent;
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (no case final no?)
            TextButton(
              onPressed: () {
                unawaited(HapticFeedback.selectionClick());
                unawaited(scope.answer(confirmed: false));
              },
              style: TextButton.styleFrom(
                foregroundColor: context.palette.muted,
              ),
              child: Text(no, style: label),
            ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(onYes());
            },
            style: TextButton.styleFrom(foregroundColor: accent),
            child: Text(yes, style: label),
          ),
        ],
      ),
    );
  }
}
