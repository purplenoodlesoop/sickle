import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";

class Equaliser extends StatefulWidget {
  const Equaliser({super.key, this.size = 12});

  final double size;

  @override
  State<Equaliser> createState() => _EqualiserState();
}

class _EqualiserState extends State<Equaliser>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => CustomPaint(
      size: Size(widget.size, widget.size),
      painter: _Bars(_controller.value, context.palette.accent),
    ),
  );
}

class _Bars extends CustomPainter {
  const _Bars(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const phases = [0.0, 0.33, 0.66];
    final width = size.width / 5;
    for (final (index, phase) in phases.indexed) {
      final wave = (0.5 + 0.5 * _triangle(t + phase)).clamp(0.2, 1.0);
      final height = size.height * wave;
      final left = index * width * 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - height, width, height),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  double _triangle(double x) {
    final phase = x % 1;
    return phase < 0.5 ? phase * 2 : 2 - phase * 2;
  }

  @override
  bool shouldRepaint(_Bars old) => old.t != t || old.color != color;
}
