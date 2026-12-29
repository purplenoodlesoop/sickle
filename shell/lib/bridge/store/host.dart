import "package:caffeine/caffeine.dart";
import "package:shell/bridge/sidebar.g.dart";

final host = Store<SidebarHost>.accum((_) => SidebarHost());
