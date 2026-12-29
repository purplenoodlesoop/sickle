import "dart:async";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:flutter/physics.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/mobile/mobile_host.dart";
import "package:shell/mobile/store/snapshots.dart";
import "package:shell/mobile/widget/mobile_sheet.dart";

class SwipeDeck extends StatefulWidget {
  const SwipeDeck({super.key});

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  late final _dx = AnimationController.unbounded(vsync: this);
  final List<StreamSubscription<Object?>> _watching = [];
  var _width = 1.0;
  var _landing = false;
  String? _held;

  Scope get _scope => Caffeine.of(context);

  MobileHost get _host => _scope.read(mobileHost);

  String? _neighbour(double dx) =>
      dx == 0 ? null : _host.neighbour(dx < 0 ? 1 : -1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_watching.isNotEmpty) {
      return;
    }
    _dx.addListener(() => unawaited(_host.pages.slide(_dx.value)));
    _watching.addAll([
      _scope.listen<double>(tabSwipeMoved, _move),
      _scope.listen<double>(tabSwipeReleased, (v) => unawaited(_release(v))),
    ]);
  }

  void _move(double delta) {
    if (_landing) {
      return;
    }
    _dx.stop();
    final next = _dx.value + delta;
    final open = _neighbour(next) != null;
    _dx.value = open ? next : _dx.value + delta * 0.25;
  }

  Future<void> _release(double velocity) async {
    if (_landing) {
      return;
    }
    final dx = _dx.value;
    final neighbour = _neighbour(dx);
    final far = dx.abs() > _width * 0.33;
    final flung = velocity.abs() > 700 && velocity.sign == dx.sign;
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 380,
      ratio: 0.92,
    );
    if (neighbour == null || !(far || flung)) {
      await _dx.animateWith(SpringSimulation(spring, dx, 0, velocity));
      return;
    }
    _landing = true;
    _held = neighbour;
    unawaited(HapticFeedback.lightImpact());
    await _dx.animateWith(
      SpringSimulation(spring, dx, dx.sign * _width, velocity),
    );
    final painted = Completer<void>();
    final watch = _scope.listen<String>(pagePainted, (tab) {
      if (tab == neighbour && !painted.isCompleted) {
        painted.complete();
      }
    });
    await _host.selectTab(neighbour);
    await painted.future.timeout(
      const Duration(milliseconds: 600),
      onTimeout: () {},
    );
    await watch.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    _held = null;
    _dx.value = 0;
    _landing = false;
  }

  @override
  void dispose() {
    for (final watch in _watching) {
      unawaited(watch.cancel());
    }
    _dx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _width = constraints.maxWidth;
      final padding = MediaQuery.paddingOf(context);
      final top = padding.top;
      final bottom = MobileSheet.collapsed + padding.bottom - 24;
      return AnimatedBuilder(
        animation: _dx,
        builder: (context, _) {
          final dx = _dx.value;
          final neighbour = _held ?? _neighbour(dx);
          if (neighbour == null) {
            return const SizedBox.shrink();
          }
          final from = dx < 0 ? _width : -_width;
          return Padding(
            padding: EdgeInsets.only(top: top, bottom: bottom),
            child: IgnorePointer(
              child: Transform.translate(
                offset: Offset(from + dx, 0),
                child: _Card(tab: neighbour),
              ),
            ),
          );
        },
      );
    },
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.tab});

  final String tab;

  @override
  Widget build(BuildContext context) {
    final path = context.state(snapshots)[tab];
    final palette = context.palette;
    final title =
        context.state(mobileHost, listen: false).state.tab(tab)?.displayTitle ??
        "";
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 24)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: path == null
            ? ColoredBox(
                color: palette.raised,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, color: palette.text),
                    ),
                  ),
                ),
              )
            : Image.file(
                File(path),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                gaplessPlayback: true,
              ),
      ),
    );
  }
}
