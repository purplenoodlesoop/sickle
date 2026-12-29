import "package:material_ui/material_ui.dart";

Future<String?> askText(
  BuildContext context, {
  required String title,
  required String confirm,
  String initial = "",
  String? hint,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      TextPrompt(title: title, confirm: confirm, initial: initial, hint: hint),
);

class TextPrompt extends StatefulWidget {
  const TextPrompt({
    required this.title,
    required this.confirm,
    required this.initial,
    this.hint,
    super.key,
  });

  final String title;
  final String confirm;
  final String initial;
  final String? hint;

  @override
  State<TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<TextPrompt> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: InputDecoration(hintText: widget.hint),
      onSubmitted: (text) => Navigator.of(context).pop(text),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text("Cancel"),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: Text(widget.confirm),
      ),
    ],
  );
}
