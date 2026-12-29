import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/overlay/model/preview.dart";

final previewRequested = Event<PreviewRequest?>();

const previewDelay = Duration(milliseconds: 650);

final preview = Store<TabPreview>.accum((ctx) {
  ctx.on(previewRequested).restart((request) async* {
    if (request == null) {
      yield (_) => const TabPreview.none();
      return;
    }
    if (ctx.current is TabPreviewNone) {
      await Future<void>.delayed(previewDelay);
    }
    final matches = ctx.read(allTabs).where((t) => t.id == request.tabId);
    final title = matches.isEmpty ? null : matches.first.title;
    try {
      final png = await ctx.read(host).preview(request.tabId);
      yield (_) => png == null || title == null
          ? const TabPreview.none()
          : TabPreview.shown(request, png, title);
    } on Object catch (_) {
      yield (_) => const TabPreview.none();
    }
  });
  return const TabPreview.none();
});
