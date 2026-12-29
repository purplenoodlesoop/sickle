import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/store/prompts.dart";
import "package:shell/mobile/widget/prompt_layer.dart";

class TextAnswer extends StatefulWidget {
  const TextAnswer({required this.prompt, super.key});

  final Prompt prompt;

  @override
  State<TextAnswer> createState() => _TextAnswerState();
}

class _TextAnswerState extends State<TextAnswer> {
  late final _text = TextEditingController(text: widget.prompt.value ?? "")
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: (widget.prompt.value ?? "").length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() =>
      Caffeine.of(context).answer(confirmed: true, value: _text.text);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 14, right: 8),
        child: PromptField(
          controller: _text,
          autofocus: true,
          onSubmitted: (_) => _send(),
        ),
      ),
      PromptButtons(yes: "OK", no: "Cancel", onYes: _send),
    ],
  );
}

class AuthAnswer extends StatefulWidget {
  const AuthAnswer({required this.prompt, super.key});

  final Prompt prompt;

  @override
  State<AuthAnswer> createState() => _AuthAnswerState();
}

class _AuthAnswerState extends State<AuthAnswer> {
  late final _user = TextEditingController(text: widget.prompt.user ?? "");
  final _password = TextEditingController();

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _send() => Caffeine.of(
    context,
  ).answer(confirmed: true, user: _user.text, password: _password.text);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!widget.prompt.passwordOnly)
        Padding(
          padding: const EdgeInsets.only(top: 14, right: 8),
          child: PromptField(
            controller: _user,
            hint: "User name",
            autofocus: _user.text.isEmpty,
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 10, right: 8),
        child: PromptField(
          controller: _password,
          hint: "Password",
          secret: true,
          autofocus: widget.prompt.passwordOnly || _user.text.isNotEmpty,
          onSubmitted: (_) => _send(),
        ),
      ),
      PromptButtons(yes: "Sign in", no: "Cancel", onYes: _send),
    ],
  );
}

class PromptField extends StatelessWidget {
  const PromptField({
    required this.controller,
    super.key,
    this.hint,
    this.secret = false,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? hint;
  final bool secret;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      obscureText: secret,
      onSubmitted: onSubmitted,
      cursorColor: palette.accent,
      style: TextStyle(fontSize: 17, color: palette.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: palette.faint),
        filled: true,
        fillColor: palette.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
