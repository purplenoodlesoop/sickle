import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";

final installLinkSubmitted = Event<String>();
final updatesChecked = Event<void>();
final extensionNoticeCleared = Event<void>();

final extensionNotice = Store<String?>.accum((ctx) {
  ctx
    ..on(installLinkSubmitted).drop((link) async* {
      yield (_) => "Installing…";
      try {
        final awaited = await ctx.read(host).installExtension(link);
        yield (_) => awaited;
      } on Object catch (error) {
        yield (_) => "$error";
      }
    })
    ..on(updatesChecked).drop((_) async* {
      yield (_) => "Checking…";
      try {
        final awaited = await ctx.read(host).checkExtensionUpdates();
        yield (_) => awaited;
      } on Object catch (error) {
        yield (_) => "$error";
      }
    })
    ..on(extensionNoticeCleared).set((_) => null);
  return null;
});
