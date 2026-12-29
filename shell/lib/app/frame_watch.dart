import "dart:async";
import "dart:math" as math;
import "dart:ui" show FramePhase, FrameTiming;

import "package:flutter/scheduler.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "frame_watch.freezed.dart";

@freezed
abstract class FrameSecond with _$FrameSecond {
  const FrameSecond._();

  const factory FrameSecond(
    int second, {
    @Default(0) int frames,
    @Default(0) int dropped,
    @Default(0) int gap,
    @Default(0) int build,
    @Default(0) int raster,
    @Default(0) int late,
    @Default(0) int facts,
    @Default(0) int updates,
    @Default("") String concerns,
  }) = _FrameSecond;

  static const droppedAfter = 20000;
  static const continuousWithin = 250000;
  static const slowAfter = 8000;

  bool get janky =>
      dropped > 0 ||
      build > slowAfter ||
      raster > slowAfter ||
      late > slowAfter;

  FrameSecond woke(int lateness) => copyWith(late: math.max(late, lateness));

  FrameSecond framed(FrameTiming timing, int? previous) {
    final vsync = timing.timestampInMicroseconds(FramePhase.vsyncStart);
    final between = previous == null ? 0 : vsync - previous;
    final continuous = between < continuousWithin;
    return copyWith(
      frames: frames + 1,
      dropped: dropped + (continuous && between > droppedAfter ? 1 : 0),
      gap: continuous ? math.max(gap, between) : gap,
      build: math.max(build, timing.buildDuration.inMicroseconds),
      raster: math.max(raster, timing.rasterDuration.inMicroseconds),
    );
  }

  FrameSecond noted(String activity) => activity == "facts"
      ? copyWith(facts: facts + 1)
      : copyWith(
          updates: updates + 1,
          concerns: {
            ...concerns.split(","),
            activity,
          }.where((c) => c.isNotEmpty).join(","),
        );

  String get _touched => concerns.isEmpty ? "" : " ($concerns)";

  String get line {
    final at = DateTime.fromMicrosecondsSinceEpoch(second * 1000000);
    String ms(int micros) => (micros / 1000).toStringAsFixed(1);
    return "${at.toIso8601String()} frames=$frames dropped=$dropped "
        "worstGap=${ms(gap)}ms build=${ms(build)}ms raster=${ms(raster)}ms "
        "dartLate=${ms(late)}ms "
        "facts=$facts updates=$updates$_touched";
  }
}

class FrameWatch {
  FrameWatch(Stream<String> activity, this._report) {
    SchedulerBinding.instance.addTimingsCallback(_timed);
    _listening = activity.listen(_noted);
    _ticking = Timer.periodic(_tick, (_) => _woke());
  }

  static const _tick = Duration(milliseconds: 20);

  late final Timer _ticking;
  final _sinceTick = Stopwatch()..start();

  void _woke() {
    final lateness = _sinceTick.elapsedMicroseconds - _tick.inMicroseconds;
    _sinceTick.reset();
    _roll();
    _current = _current.woke(lateness);
  }

  final Future<void> Function(String) _report;

  late final StreamSubscription<String> _listening;
  var _current = FrameSecond(_now);
  int? _lastVsync;

  static int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  void _timed(List<FrameTiming> timings) {
    for (final timing in timings) {
      _roll();
      _current = _current.framed(timing, _lastVsync);
      _lastVsync = timing.timestampInMicroseconds(FramePhase.vsyncStart);
    }
  }

  void _noted(String activity) {
    _roll();
    _current = _current.noted(activity);
  }

  void _roll() {
    final now = _now;
    if (now == _current.second) {
      return;
    }
    if (_current.janky) {
      _write(_current.line);
    }
    _current = FrameSecond(now);
  }

  void _write(String line) {
    unawaited(_report(line).catchError((Object _) {}));
  }

  Future<void> stop() {
    _ticking.cancel();
    return _listening.cancel();
  }
}
