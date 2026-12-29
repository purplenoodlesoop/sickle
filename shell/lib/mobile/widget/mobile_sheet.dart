import "dart:async";
import "dart:math" as math;

import "package:flutter/physics.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/mobile/mobile_host.dart";
import "package:shell/mobile/store/find.dart";
import "package:shell/mobile/store/security.dart";
import "package:shell/mobile/store/sheet.dart";
import "package:shell/mobile/store/snapshots.dart";
import "package:shell/mobile/widget/find_row.dart";
import "package:shell/mobile/widget/magnified.dart";
import "package:shell/mobile/widget/sheet_layer.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/sidebar/widget/sidebar_shell.dart";
import "package:shell/sidebar/widget/tab_icon.dart";
import "package:shell/update/model/notice.dart";
import "package:shell/update/store/notice.dart";

class MobileSheet extends StatefulWidget {
  const MobileSheet({super.key});

  static const handleRow = 18.0;
  static const addressRow = 48.0;
  static const collapsed = handleRow + addressRow;
  static const half = 0.6;
  static const snaps = [0.0, half, 1.0];
  static const contentFloor = 440.0;

  @override
  State<MobileSheet> createState() => _MobileSheetState();
}

class _MobileSheetState extends State<MobileSheet>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(vsync: this);
  final List<StreamSubscription<Object?>> _watching = [];
  var _travel = 1.0;
  var _full = false;
  var _settled = 0.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_watching.isNotEmpty) {
      return;
    }
    final scope = Caffeine.of(context);
    _watching.addAll([
      scope.listen<double>(sheetDragged, _drag),
      scope.listen<double>(sheetReleased, _release),
      scope.stream(sheetOpen).listen(_follow),
    ]);
  }

  void _drag(double dy) {
    _position.stop();
    final raw = _position.value - dy / _travel;
    _position.value = raw > 1
        ? 1 + (raw - 1) * 0.3
        : raw < 0
        ? raw * 0.3
        : raw;
  }

  double _target(double velocity) {
    final at = _position.value;
    if (velocity.abs() > 1.2) {
      final ahead = velocity > 0
          ? MobileSheet.snaps.where((s) => s > at + 0.02)
          : MobileSheet.snaps.reversed.where((s) => s < at - 0.02);
      return ahead.firstOrNull ?? (velocity > 0 ? 1.0 : 0.0);
    }
    return MobileSheet.snaps.reduce(
      (a, b) => (a - at).abs() < (b - at).abs() ? a : b,
    );
  }

  void _release(double pixelsPerSecond) {
    final velocity = -pixelsPerSecond / _travel;
    final target = _target(velocity);
    unawaited(_settle(target, velocity));
    Caffeine.of(context).fire(target > 0 ? sheetOpened : sheetClosed, null);
  }

  void _follow(bool open) {
    final at = _position.value;
    if (open && at < 0.05) {
      unawaited(_settle(MobileSheet.half, 0));
    } else if (!open && at > 0) {
      unawaited(_settle(0, 0));
    }
  }

  Future<void> _settle(double target, double velocity) async {
    if (target != _settled) {
      unawaited(HapticFeedback.lightImpact());
    }
    _settled = target;
    _full = target >= 1;
    await _position.animateWith(
      SpringSimulation(
        SpringDescription.withDampingRatio(
          mass: 1,
          stiffness: 420,
          ratio: 0.86,
        ),
        _position.value,
        target,
        velocity,
      ),
    );
  }

  @override
  void dispose() {
    for (final watch in _watching) {
      unawaited(watch.cancel());
    }
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final padding = MediaQuery.paddingOf(context);
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      final low =
          MobileSheet.collapsed +
          (keyboard > padding.bottom ? keyboard : padding.bottom);
      final high = constraints.maxHeight - padding.top - 12;
      _travel = high - low;
      return AnimatedBuilder(
        animation: _position,
        builder: (context, sheet) {
          final at = _position.value;
          final height = low + at * _travel;
          final dim = (at / MobileSheet.half).clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                ignoring: at <= 0.01,
                child: GestureDetector(
                  onTap: () => Caffeine.of(context).fire(sheetClosed, null),
                  child: ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.45 * dim)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: height,
                child: _Body(open: at, locked: !_full, child: sheet!),
              ),
            ],
          );
        },
        child: _Content(
          floor: math.min(
            MobileSheet.contentFloor,
            high - MobileSheet.collapsed,
          ),
        ),
      );
    },
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.open, required this.locked, required this.child});

  final double open;
  final bool locked;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 18,
          offset: Offset(0, -2),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HandleRow(),
          const _AddressRow(),
          Expanded(
            child: _Dragging(
              child: ScrollConfiguration(
                behavior: _SheetScrolling(locked: locked),
                child: Opacity(
                  opacity: (open / 0.3).clamp(0.0, 1.0),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SheetScrolling extends MaterialScrollBehavior {
  const _SheetScrolling({required this.locked});

  final bool locked;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      locked ? const _Held() : super.getScrollPhysics(context);

  @override
  bool shouldNotify(_SheetScrolling oldDelegate) =>
      oldDelegate.locked != locked;
}

class _Held extends ClampingScrollPhysics {
  const _Held({super.parent});

  @override
  _Held applyTo(ScrollPhysics? ancestor) =>
      _Held(parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) =>
      position.axis == Axis.horizontal &&
      super.shouldAcceptUserOffset(position);
}

class _Content extends StatelessWidget {
  const _Content({required this.floor});

  final double floor;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: floor,
        maxHeight: constraints.maxHeight < floor
            ? floor
            : constraints.maxHeight,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          child: const PullDown(child: Magnified(child: SidebarShell())),
        ),
      ),
    ),
  );
}

/// Moves the sheet with a vertical drag, except one that starts in the strip
/// along the bottom edge where Android's own swipe home begins: the system
/// takes that swipe over, and the start it lets through must not open the
/// sheet.
class _Dragging extends StatefulWidget {
  const _Dragging({required this.child});

  final Widget child;

  @override
  State<_Dragging> createState() => _DraggingState();
}

class _DraggingState extends State<_Dragging> {
  var _system = false;
  var _moved = false;

  bool _inSystemStrip(Offset global) {
    final query = MediaQuery.of(context);
    final strip = math.max(
      query.systemGestureInsets.bottom,
      query.viewPadding.bottom,
    );
    return global.dy >= query.size.height - strip;
  }

  @override
  Widget build(BuildContext context) {
    final scope = Caffeine.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (d) {
        _system = _inSystemStrip(d.globalPosition);
        _moved = false;
      },
      onVerticalDragUpdate: (d) {
        if (_system) {
          return;
        }
        _moved = true;
        scope.fire(sheetDragged, d.delta.dy);
      },
      onVerticalDragEnd: (d) {
        if (_system) {
          _system = false;
          return;
        }
        scope.fire(sheetReleased, d.velocity.pixelsPerSecond.dy);
      },
      onVerticalDragCancel: () {
        if (!_system && _moved) {
          scope.fire<double>(sheetReleased, 0);
        }
        _system = false;
      },
      child: widget.child,
    );
  }
}

class _HandleRow extends StatelessWidget {
  const _HandleRow();

  @override
  Widget build(BuildContext context) {
    final tab = context.state(tiers)?.selected;
    final palette = context.palette;
    return _Dragging(
      child: SizedBox(
        height: MobileSheet.handleRow,
        child: Stack(
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: context.state(updateNotice) is NoNotice
                      ? palette.muted
                      : palette.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 2.5,
              child: _Loading(loading: tab?.loading ?? false),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: loading ? 1 : 0,
    duration: const Duration(milliseconds: 220),
    child: LinearProgressIndicator(
      minHeight: 2.5,
      backgroundColor: Colors.transparent,
      color: context.palette.accent,
    ),
  );
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.85,
    child: IconButton(
      icon: Icon(icon, size: 20),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 38, height: 40),
      color: context.palette.text,
      disabledColor: context.palette.faint,
      onPressed: enabled
          ? () {
              unawaited(HapticFeedback.selectionClick());
              onTap();
            }
          : null,
    ),
  );
}

class _AddressRow extends StatelessWidget {
  const _AddressRow();

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 180),
    child: context.state(finding)
        ? const SizedBox(height: MobileSheet.addressRow, child: FindRow())
        : const _Address(),
  );
}

class _Address extends StatelessWidget {
  const _Address();

  @override
  Widget build(BuildContext context) {
    final scope = Caffeine.of(context);
    final palette = context.palette;
    final page = context.state(tiers)?.selected;
    final url = page?.url;
    final address = url == null ? null : Uri.tryParse(url);
    final web =
        address != null &&
        (address.isScheme("http") || address.isScheme("https"));
    final place = url == null
        ? null
        : web
        ? address.host
        : page?.title ?? url;
    final host = scope.read(mobileHost);
    return _Dragging(
      child: GestureDetector(
        onHorizontalDragUpdate: (d) => scope.fire(tabSwipeMoved, d.delta.dx),
        onHorizontalDragEnd: (d) =>
            scope.fire(tabSwipeReleased, d.velocity.pixelsPerSecond.dx),
        child: SizedBox(
          height: MobileSheet.addressRow,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                _NavButton(
                  icon: Icons.refresh,
                  enabled: page != null,
                  onTap: () => unawaited(host.reload()),
                ),
                _NavButton(
                  icon: Icons.arrow_forward_ios,
                  enabled: page?.canGoForward ?? false,
                  onTap: () => unawaited(host.goForward()),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Pressable(
                    scale: 0.97,
                    child: Material(
                      color: palette.raised,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          unawaited(HapticFeedback.selectionClick());
                          unawaited(host.openCommandBar(url));
                        },
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (page != null) ...[
                                  if (web &&
                                      context
                                          .state(insecureTabs)
                                          .contains(page.id))
                                    Icon(
                                      Icons.no_encryption_outlined,
                                      size: 18,
                                      color: palette.danger,
                                      semanticLabel: "Not secure",
                                    )
                                  else
                                    TabIcon(tab: page, size: 18),
                                  const SizedBox(width: 10),
                                ],
                                Flexible(
                                  child: Text(
                                    place ?? "Search or enter address",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: place == null
                                          ? palette.muted
                                          : palette.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Pressable(
                  scale: 0.85,
                  child: IconButton(
                    icon: const Icon(Icons.add, size: 26),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 40,
                    ),
                    color: palette.text,
                    tooltip: "New tab",
                    onPressed: () {
                      unawaited(HapticFeedback.selectionClick());
                      unawaited(host.openCommandBar(null));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
