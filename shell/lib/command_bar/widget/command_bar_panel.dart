import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/sidebar/widget/selection_pill.dart";
import "package:shell/sidebar/widget/tiers_list.dart";

class CommandBarPanel extends StatefulWidget {
  const CommandBarPanel({super.key});

  @override
  State<CommandBarPanel> createState() => _CommandBarPanelState();
}

const fieldTop = 0.28;

class _CommandBarPanelState extends State<CommandBarPanel> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  var _generation = -1;
  var _still = false;

  void _typed() {
    if (!_still) {
      setState(() => _still = true);
    }
  }

  void _moved(PointerHoverEvent event) {
    if (_still && event.delta != Offset.zero) {
      setState(() => _still = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _prefill(String query, int generation) {
    if (generation == _generation) {
      return;
    }
    _generation = generation;
    _still = true;
    _controller
      ..text = query
      ..selection = TextSelection(baseOffset: 0, extentOffset: query.length);
    _focus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    _typed();
    final scope = Caffeine.of(context);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        commandBarClosed(scope);
      case LogicalKeyboardKey.arrowDown:
        resultMoved(scope, 1);
      case LogicalKeyboardKey.arrowUp:
        resultMoved(scope, -1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        resultRun(scope);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final bar = context.state(commandBar);
    _prefill(bar.query, bar.generation);
    return LayoutBuilder(
      builder: (context, constraints) {
        final phone = Device.phone;
        final width = phone
            ? constraints.maxWidth - 16
            : bar.standalone
            ? constraints.maxWidth - 48
            : (constraints.maxWidth * 0.72).clamp(360.0, 760.0);
        final maxHeight = phone
            ? constraints.maxHeight
            : bar.standalone
            ? constraints.maxHeight - 48
            : constraints.maxHeight * 0.62;
        final up = phone ? VerticalDirection.up : VerticalDirection.down;
        return Padding(
          padding: EdgeInsets.only(
            top: bar.standalone || phone ? 0 : constraints.maxHeight * fieldTop,
          ),
          child: Align(
            alignment: phone ? Alignment.bottomCenter : Alignment.topCenter,
            child: GestureDetector(
              onTap: () {},
              onPanStart: bar.standalone
                  ? (_) => unawaited(
                      context.state(host, listen: false).dragWindow(),
                    )
                  : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: width,
                  maxHeight: maxHeight,
                ),
                child: Material(
                  color: context.palette.background,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 24,
                  shadowColor: Colors.black87,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    verticalDirection: up,
                    children: [
                      Focus(
                        onKeyEvent: _onKey,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focus,
                          autofocus: true,
                          textInputAction: TextInputAction.go,
                          onSubmitted: Device.phone
                              ? (_) => resultRun(Caffeine.of(context))
                              : null,
                          style: TextStyle(
                            fontSize: Device.phone ? 19 : 17,
                            color: context.palette.text,
                          ),
                          decoration: InputDecoration(
                            hintText: "Search, address, tab or command",
                            hintStyle: TextStyle(color: context.palette.muted),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 18,
                            ),
                            prefixIcon: _Handle(
                              draggable: bar.standalone,
                              child: Icon(
                                Icons.search,
                                size: 20,
                                color: context.palette.muted,
                              ),
                            ),
                          ),
                          onChanged: (text) {
                            _typed();
                            queryTyped(Caffeine.of(context), text);
                          },
                        ),
                      ),
                      if (bar.results.isNotEmpty) const Divider(height: 1),
                      Flexible(
                        child: Listener(
                          onPointerHover: _moved,
                          child: SingleChildScrollView(
                            reverse: phone,
                            padding: const EdgeInsets.all(6),
                            child: SelectionHost(
                              child: Column(
                                verticalDirection: up,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (index, result)
                                      in bar.results.indexed)
                                    if (result.kind == ResultKind.url ||
                                        result.kind == ResultKind.search)
                                      _ResultRow(
                                        key: ValueKey(result.kind),
                                        result: result,
                                        selected: index == bar.selected,
                                        index: index,
                                        quiet: _still,
                                      )
                                    else
                                      Appear(
                                        key: ValueKey(result.id),
                                        child: _ResultRow(
                                          result: result,
                                          selected: index == bar.selected,
                                          index: index,
                                          quiet: _still,
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.result,
    required this.selected,
    required this.index,
    required this.quiet,
    super.key,
  });

  final CommandResult result;
  final bool quiet;
  final bool selected;
  final int index;

  @override
  Widget build(BuildContext context) {
    final phone = Device.phone;
    final row = InkWell(
      borderRadius: BorderRadius.circular(8),
      hoverColor: quiet ? Colors.transparent : null,
      onTap: () {
        final scope = Caffeine.of(context);
        resultMoved(
          scope,
          index - context.state(commandBar, listen: false).selected,
        );
        resultRun(scope);
      },
      child: MeasuredSelection(
        selected: selected,
        child: Container(
          height: phone ? 52 : 36,
          padding: EdgeInsets.symmetric(horizontal: phone ? 16 : 12),
          child: Row(
            children: [
              Icon(
                _icon(result.kind),
                size: phone ? 22 : 16,
                color: context.palette.muted,
              ),
              SizedBox(width: phone ? 16 : 10),
              Expanded(
                child: Text(
                  result.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: phone ? 17 : 14,
                    color: context.palette.text,
                  ),
                ),
              ),
              if (result.subtitle case final String subtitle)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: phone ? 14 : 12,
                    color: context.palette.faint,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return phone ? Pressable(scale: 0.97, child: row) : row;
  }

  IconData _icon(ResultKind kind) => switch (kind) {
    ResultKind.url => Icons.link,
    ResultKind.search || ResultKind.suggestion => Icons.search,
    ResultKind.tab => Icons.tab,
    ResultKind.archived => Icons.inventory_2_outlined,
    ResultKind.history => Icons.history,
    ResultKind.space => Icons.grid_view,
    ResultKind.action => Icons.bolt,
  };
}

class _Handle extends StatelessWidget {
  const _Handle({required this.draggable, required this.child});

  final bool draggable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!draggable) {
      return child;
    }
    return MouseRegion(
      cursor: SystemMouseCursors.move,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (_) =>
            unawaited(context.state(host, listen: false).dragWindow()),
        child: child,
      ),
    );
  }
}
