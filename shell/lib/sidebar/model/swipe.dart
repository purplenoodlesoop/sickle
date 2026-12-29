import "dart:ui";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";

part "swipe.freezed.dart";

@freezed
sealed class SwipePhase with _$SwipePhase {
  const factory SwipePhase.idle() = SwipeIdle;
  const factory SwipePhase.scrolling() = SwipeScrolling;
  const factory SwipePhase.dragging(double offset) = SwipeDragging;
  const factory SwipePhase.settling({
    required double from,
    required int towards,
    required String? enteringId,
    required TiersView? leaving,
  }) = SwipeSettling;
  const factory SwipePhase.waiting(String enteringId) = SwipeWaiting;
}

@freezed
abstract class SpaceSwipe with _$SpaceSwipe {
  const SpaceSwipe._();

  const factory SpaceSwipe({
    String? shownId,
    @Default(SwipePhase.idle()) SwipePhase phase,
    DateTime? coolUntil,
  }) = _SpaceSwipe;

  static const idle = SpaceSwipe();

  SpaceSwipe shown(
    String id, {
    required TiersView? leaving,
    required IList<SpaceSummary> order,
  }) {
    final previous = shownId;
    if (previous == null || previous == id) {
      return copyWith(shownId: id);
    }
    return switch (phase) {
      SwipeIdle() => copyWith(
        shownId: id,
        phase: SwipePhase.settling(
          from: 0,
          towards: order.direction(from: previous, to: id),
          enteringId: id,
          leaving: leaving,
        ),
      ),
      SwipeSettling(:final enteringId) when enteringId == id => copyWith(
        shownId: id,
      ),
      _ => copyWith(shownId: id, phase: const SwipePhase.idle()),
    };
  }

  SpaceSwipe moved(Offset delta) => switch (phase) {
    SwipeIdle() => copyWith(
      phase: delta.dx.abs() >= delta.dy.abs()
          ? SwipePhase.dragging(delta.dx)
          : const SwipePhase.scrolling(),
    ),
    SwipeDragging(:final offset) => copyWith(
      phase: SwipePhase.dragging(offset + delta.dx),
    ),
    _ => this,
  };

  bool get releasable => switch (phase) {
    SwipeDragging() || SwipeScrolling() => true,
    _ => false,
  };

  SpaceSwipe snappedBack() => switch (phase) {
    SwipeDragging(:final offset) => copyWith(
      phase: SwipePhase.settling(
        from: offset,
        towards: 0,
        enteringId: null,
        leaving: null,
      ),
    ),
    _ => copyWith(phase: const SwipePhase.idle()),
  };

  SpaceSwipe committed(
    String target, {
    required TiersView? leaving,
    required DateTime until,
  }) => switch (phase) {
    SwipeDragging(:final offset) => copyWith(
      phase: SwipePhase.settling(
        from: offset,
        towards: offset < 0 ? -1 : 1,
        enteringId: target,
        leaving: leaving,
      ),
      coolUntil: until,
    ),
    _ => this,
  };

  SpaceSwipe settled() => switch (phase) {
    SwipeSettling(:final enteringId)
        when enteringId == null || enteringId == shownId =>
      copyWith(phase: const SwipePhase.idle()),
    SwipeSettling(:final enteringId?) => copyWith(
      phase: SwipePhase.waiting(enteringId),
    ),
    _ => this,
  };

  bool coolingAt(DateTime now) {
    final until = coolUntil;
    return until != null && now.isBefore(until);
  }
}

extension SpaceOrder on IList<SpaceSummary> {
  IList<SpaceSummary> get live => where((s) => !s.archived).toIList();

  String? neighbour(String? of, int step) {
    final all = live;
    final index = all.indexWhere((s) => s.id == of);
    if (index < 0 || all.length < 2) {
      return null;
    }
    return all[(index + step + all.length) % all.length].id;
  }

  int direction({required String from, required String to}) {
    final all = live;
    final a = all.indexWhere((s) => s.id == from);
    final b = all.indexWhere((s) => s.id == to);
    return b > a ? -1 : 1;
  }
}
