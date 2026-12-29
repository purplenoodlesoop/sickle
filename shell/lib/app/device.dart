import "package:flutter/foundation.dart";

class Device {
  const Device._();

  static bool get phone =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}
