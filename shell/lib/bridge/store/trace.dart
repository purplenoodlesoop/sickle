import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";

Future<void> _quietly(Future<void> call) async {
  try {
    await call;
  } on Object catch (_) {
    return;
  }
}

extension Tracing on Scope {
  void trace(String label) => unawaited(_quietly(read(host).trace(label)));
}

extension TracingAcc<T> on StoreAcc<T> {
  void trace(String label) => unawaited(_quietly(read(host).trace(label)));
}
