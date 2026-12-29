import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";

final widthMeasured = Event<double>();

final reportedWidth = Store<double?>.accum((ctx) {
  ctx.on(widthMeasured).restart((width) async* {
    if (ctx.current == width || ctx.read(panel) != Panel.none) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await ctx.read(host).setSidebarWidth(width);
    yield (_) => width;
  });
  return null;
});
