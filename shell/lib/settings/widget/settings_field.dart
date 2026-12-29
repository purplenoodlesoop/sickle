import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";

class SettingsField extends StatelessWidget {
  const SettingsField({
    required this.controller,
    required this.hint,
    super.key,
    this.lines = 1,
    this.mono = false,
    this.onBackground = false,
  });

  final TextEditingController controller;
  final String hint;
  final int lines;
  final bool mono;
  final bool onBackground;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: TextField(
      controller: controller,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      style: TextStyle(
        fontSize: 12,
        color: context.palette.text,
        fontFamily: mono ? "Menlo" : null,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: TextStyle(color: context.palette.muted, fontSize: 12),
        filled: true,
        fillColor: onBackground
            ? context.palette.background
            : context.palette.raised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      ),
    ),
  );
}
