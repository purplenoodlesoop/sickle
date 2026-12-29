import "dart:async";

import "dart:ui" as ui;

import "package:caffeine/caffeine.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:shell/command_bar/store/command_bar.dart"
    show commandBarOpened, queryTyped, resultMoved, resultRun;
import "package:shell/command_bar/store/command_bar.dart" as bar;

class DevelopmentSnapshotChannel {
  const DevelopmentSnapshotChannel(
    this.scope, {
    required this.view,
    this.commandBar = false,
  });

  final Scope scope;
  final int view;
  final bool commandBar;

  MethodChannel get _channel => MethodChannel("sickle/snapshot.$view");

  void install() => _channel.setMethodCallHandler(_handle);

  void uninstall() => _channel.setMethodCallHandler(null);

  Future<Object?> _handle(MethodCall call) async {
    switch (call.method) {
      case "capture":
        return _capture();
      case "query":
        if (commandBar) {
          final open = scope.read(bar.commandBar).open;
          if (!open) {
            scope.fire(commandBarOpened, (query: null, standalone: false));
          }
          queryTyped(scope, call.arguments as String? ?? "");
        }
        return null;
      case "run":
        if (commandBar) {
          scope
            ..read(bar.commandBar)
            ..fire(resultRun, null);
        }
        return null;
      case "move":
        if (commandBar) {
          scope
            ..read(bar.commandBar)
            ..fire(resultMoved, call.arguments as int);
        }
        return null;
      default:
        throw MissingPluginException(call.method);
    }
  }

  Future<Uint8List?> _capture() async {
    final view = WidgetsBinding.instance.renderViews
        .where((v) => v.flutterView.viewId == this.view)
        .firstOrNull;
    if (view == null) {
      return null;
    }
    final boundary = _firstBoundary(view);
    if (boundary == null) {
      return null;
    }
    final image = await boundary.toImage(
      pixelRatio: view.flutterView.devicePixelRatio,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  RenderRepaintBoundary? _firstBoundary(RenderObject root) {
    RenderRepaintBoundary? found;
    root.visitChildren((child) {
      found ??= switch (child) {
        final RenderRepaintBoundary boundary => boundary,
        _ => _firstBoundary(child),
      };
    });
    return found;
  }
}
