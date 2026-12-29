import "package:caffeine/caffeine.dart";
import "package:flutter/widgets.dart";

final navigatorKey = Store<GlobalKey<NavigatorState>>.accum(
  (_) => GlobalKey<NavigatorState>(),
);
