import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/mobile/mobile_host.dart";
import "package:shell/mobile/store/peek.dart";

class PeekLayer extends StatefulWidget {
  const PeekLayer({super.key});

  static const share = 0.6;
  static const header = 52.0;

  @override
  State<PeekLayer> createState() => _PeekLayerState();
}

class _PeekLayerState extends State<PeekLayer> {
  String? _placed;
  double? _top;

  void _place(Peeked? shown, double top) {
    final url = shown == null ? null : _placed ?? shown.url;
    if (url == _placed && top == _top) {
      return;
    }
    if (shown == null && _placed == null) {
      return;
    }
    _placed = shown == null ? null : url;
    _top = top;
    final pages = Caffeine.of(context).read(mobileHost).pages;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(pages.peek(shown == null ? null : url, top)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = context.state(peek);
    final height = MediaQuery.sizeOf(context).height;
    final top = height * (1 - PeekLayer.share);
    _place(shown, top + PeekLayer.header);
    if (shown == null) {
      return const SizedBox.shrink();
    }
    final scope = Caffeine.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => scope.fire(peekClosed, null),
          child: const ColoredBox(color: Color(0x73000000)),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: top,
          height: PeekLayer.header,
          child: _Header(shown),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.shown);

  final Peeked shown;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final scope = Caffeine.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: palette.text),
            tooltip: "Close",
            onPressed: () => scope.fire(peekClosed, null),
          ),
          Expanded(
            child: Text(
              shown.title.isEmpty || shown.blocking ? shown.place : shown.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.text, fontSize: 15),
            ),
          ),
          if (shown.blocking)
            const SizedBox(width: 48)
          else
            IconButton(
              icon: Icon(Icons.open_in_full, color: palette.text),
              tooltip: "Open as tab",
              onPressed: () async {
                await scope.fire(peekClosed, null).settled;
                await scope.read(mobileHost).openTab(shown.url);
              },
            ),
        ],
      ),
    );
  }
}
