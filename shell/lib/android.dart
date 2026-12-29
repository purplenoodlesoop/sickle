import "dart:async";

import "package:flutter/widgets.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/mobile_app.dart";
import "package:shell/mobile/mobile_runtime.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final runtime = MobileRuntime(PageHost());
  unawaited(runtime.start());
  runApp(MobileApp(runtime: runtime));
}
