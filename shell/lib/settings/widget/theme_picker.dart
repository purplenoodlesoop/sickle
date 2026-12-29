import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";

class HueStrip extends StatelessWidget {
  const HueStrip({required this.base, required this.onPicked, super.key});

  final String base;
  final ValueChanged<String> onPicked;

  static const stops = [
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF00FFFF),
    Color(0xFF0000FF),
    Color(0xFFFF00FF),
    Color(0xFFFF0000),
  ];

  static String hexOf(Color color) {
    final digits = (color.toARGB32() & 0xFFFFFF).toRadixString(16);
    return "#${digits.padLeft(6, "0").toUpperCase()}";
  }

  static Color? parse(String hex) {
    final clean = hex.replaceFirst("#", "").trim();
    if (clean.length != 6) {
      return null;
    }
    final value = int.tryParse(clean, radix: 16);
    return value == null ? null : Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) {
    final current = parse(base);
    final hue = current == null ? 0.0 : HSLColor.fromColor(current).hue;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void pick(double dx) {
          final fraction = (dx / width).clamp(0.0, 1.0);
          final picked = HSLColor.fromAHSL(
            1,
            fraction * 360,
            0.85,
            0.66,
          ).toColor();
          onPicked(hexOf(picked));
        }

        return GestureDetector(
          onTapDown: (details) => pick(details.localPosition.dx),
          onHorizontalDragUpdate: (details) => pick(details.localPosition.dx),
          child: SizedBox(
            height: 22,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: stops),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Positioned(
                  left: (hue / 360 * width - 5).clamp(0.0, width - 10),
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 18,
                    decoration: BoxDecoration(
                      color: current ?? Colors.white,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: context.palette.lift,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HexField extends StatefulWidget {
  const HexField({required this.base, required this.onCommit, super.key});

  final String base;
  final ValueChanged<String> onCommit;

  @override
  State<HexField> createState() => _HexFieldState();
}

class _HexFieldState extends State<HexField> {
  late final _controller = TextEditingController(text: widget.base);

  @override
  void didUpdateWidget(HexField old) {
    super.didUpdateWidget(old);
    if (old.base != widget.base && !_controller.text.contains(widget.base)) {
      _controller.text = widget.base;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _commit(String text) {
    final color = HueStrip.parse(text);
    if (color != null) {
      widget.onCommit(HueStrip.hexOf(color));
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 84,
    child: TextField(
      controller: _controller,
      onSubmitted: _commit,
      onEditingComplete: () => _commit(_controller.text),
      style: TextStyle(
        fontSize: 12,
        color: context.palette.text,
        fontFamily: "Menlo",
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: context.palette.raised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    ),
  );
}
