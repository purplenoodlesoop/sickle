import "dart:typed_data";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/overlay/model/preview.dart";
import "package:shell/overlay/store/preview.dart";

class PreviewLayer extends StatelessWidget {
  const PreviewLayer({super.key});

  static const width = 240.0;
  static const thumbnailHeight = 150.0;
  static const height = 196.0;
  static const margin = 8.0;

  @override
  Widget build(BuildContext context) => switch (context.state(preview)) {
    TabPreviewShown(:final at, :final png, :final title) => LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.only(
          left: at.x.clamp(0.0, constraints.maxWidth - width - margin),
          top: at.y.clamp(margin, constraints.maxHeight - height - margin),
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: IgnorePointer(
            child: PreviewCard(png: png, title: title),
          ),
        ),
      ),
    ),
    TabPreviewNone() => const SizedBox.shrink(),
  };
}

class PreviewCard extends StatelessWidget {
  const PreviewCard({required this.png, required this.title, super.key});

  final Uint8List png;
  final String title;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 120),
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset((1 - t) * -4, 0), child: child),
    ),
    child: Material(
      color: context.palette.raised,
      elevation: 18,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: PreviewLayer.width,
        height: PreviewLayer.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: PreviewLayer.thumbnailHeight,
              child: Image.memory(
                png,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                gaplessPlayback: true,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: context.palette.text),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
