import "dart:async";
import "dart:developer";
import "dart:io";
import "dart:ui" show FramePhase, FrameTiming;

import "package:flutter/gestures.dart";
import "package:flutter/scheduler.dart";

/// Opt-in tracing of every frame, pointer event and sidebar scroll position,
/// for taking a choppy scroll apart frame by frame. Off unless Sickle starts
/// with SICKLE_PROBE=1; then it writes dart.txt beside the Mac's own trace, in
/// the folder the Mac names, one line per event, led by Dart's monotonic clock
/// in microseconds, which the engine's frame times share:
/// - `begin`: a frame starting, with the engine's vsync time for it;
/// - `frame`: a finished frame's vsync, build and raster times;
/// - `pointer`: an input event as Dart handles it, with the time the Mac made
///   it in microseconds of CACurrentMediaTime;
/// - `scrolled`: the sidebar list's offset after it moved.
final class FrameProbe {
  FrameProbe._(this._sink) {
    SchedulerBinding.instance
      ..addTimingsCallback(_timed)
      ..addPersistentFrameCallback((_) => _began());
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointed);
    Timer.periodic(const Duration(milliseconds: 500), (_) => _flush());
    _note("probe started");
  }

  /// The running probe, when Sickle was asked for one.
  static FrameProbe? current;

  final IOSink _sink;
  final _buffer = StringBuffer();

  static void startIfAsked() {
    final folder = Platform.environment["SICKLE_PROBE_FOLDER"];
    if (Platform.environment["SICKLE_PROBE"] == "1" && folder != null) {
      current = FrameProbe._(File("$folder/dart.txt").openWrite());
    }
  }

  void scrolled(double pixels) =>
      _note("scrolled pixels=${pixels.toStringAsFixed(2)}");

  void _note(String line) => _buffer
    ..write(Timeline.now)
    ..write(" ")
    ..writeln(line);

  void _flush() {
    if (_buffer.isNotEmpty) {
      _sink.write(_buffer.toString());
      _buffer.clear();
    }
  }

  void _began() {
    final vsync = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _note("begin vsync=${vsync.inMicroseconds}");
  }

  void _timed(List<FrameTiming> timings) {
    for (final t in timings) {
      int at(FramePhase phase) => t.timestampInMicroseconds(phase);
      _note(
        "frame n=${t.frameNumber} vsync=${at(FramePhase.vsyncStart)} "
        "build=${at(FramePhase.buildStart)}-${at(FramePhase.buildFinish)} "
        "raster=${at(FramePhase.rasterStart)}-${at(FramePhase.rasterFinish)}",
      );
    }
  }

  void _pointed(PointerEvent event) {
    if (event is PointerHoverEvent) {
      return;
    }
    final delta = switch (event) {
      PointerScrollEvent(:final scrollDelta) => scrollDelta.dy,
      PointerPanZoomUpdateEvent(:final panDelta) => panDelta.dy,
      _ => 0.0,
    };
    _note(
      "pointer made=${event.timeStamp.inMicroseconds} "
      "kind=${event.runtimeType} view=${event.viewId} "
      "dy=${delta.toStringAsFixed(2)}",
    );
  }
}
