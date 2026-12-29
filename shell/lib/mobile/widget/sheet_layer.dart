import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/command_bar/widget/command_bar_panel.dart";
import "package:shell/mobile/store/sheet.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/overlay/widget/menu_panel.dart";

class PullDown extends StatefulWidget {
  const PullDown({required this.child, super.key});

  final Widget child;

  @override
  State<PullDown> createState() => _PullDownState();
}

class _PullDownState extends State<PullDown> {
  var _pulling = false;

  bool _noticed(ScrollNotification note) {
    if (note.metrics.axis != Axis.vertical) {
      return false;
    }
    final scope = Caffeine.of(context);
    final drag = switch (note) {
      OverscrollNotification(:final dragDetails?) => dragDetails,
      ScrollUpdateNotification(:final dragDetails?) when _pulling =>
        dragDetails,
      _ => null,
    };
    if (drag != null && (_pulling || drag.delta.dy > 0)) {
      _pulling = true;
      scope.fire(sheetDragged, drag.delta.dy * 1.32);
    }
    if (note is ScrollEndNotification && _pulling) {
      _pulling = false;
      scope.fire(
        sheetReleased,
        (note.dragDetails?.velocity.pixelsPerSecond.dy ?? 0) * 1.32,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _noticed,
        child: widget.child,
      );
}

class _Scrim extends StatelessWidget {
  const _Scrim({required this.shown, required this.onTap});

  final bool shown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: GestureDetector(
      onTap: onTap,
      child: const ColoredBox(color: Color(0x73000000)),
    ),
  );
}

class MenuSheet extends StatelessWidget {
  const MenuSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final request = context.state(menu);
    if (request == null) {
      return const SizedBox.shrink();
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        _Scrim(
          shown: true,
          onTap: () => Caffeine.of(context).fire(menuClosed, null),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: MenuPanel(key: ValueKey(request), request: request),
        ),
      ],
    );
  }
}

class CommandLayer extends StatelessWidget {
  const CommandLayer({super.key});

  @override
  Widget build(BuildContext context) {
    if (!context.state(commandBarOpen)) {
      return const SizedBox.shrink();
    }
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        _Scrim(
          shown: true,
          onTap: () => Caffeine.of(context).fire(commandBarClosed, null),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 8,
            bottom: keyboard > 0
                ? keyboard + 8
                : MediaQuery.paddingOf(context).bottom + 8,
          ),
          child: const CommandBarPanel(),
        ),
      ],
    );
  }
}
