import "package:flutter/widgets.dart";
import "package:shell/app/frame_probe.dart";
import "package:shell/app/frame_watch.dart";
import "package:shell/app/views.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/core/core_runtime.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final host = CoreHost();
  final core = CoreRuntime(host)..install();
  FrameWatch(core.session.activity, host.framesJanked);
  FrameProbe.startIfAsked();
  runWidget(SickleViews(core: core.session));
}
