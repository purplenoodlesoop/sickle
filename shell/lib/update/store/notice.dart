import "package:caffeine/caffeine.dart";
import "package:shell/core/core_port.dart";
import "package:shell/update/model/notice.dart";

final noticeRendered = Event<Notice>();

final updateNotice = Store<Notice>.accum((ctx) {
  final updater = ctx.read(corePort).updater;
  final listening = updater?.notices.listen(
    (notice) => ctx.fire(noticeRendered, notice),
  );
  ctx
    ..on(noticeRendered).set((notice) => notice)
    ..on(ctx.dispose).parallel((_) async* {
      await listening?.cancel();
    });
  return updater?.current ?? const Notice.none();
});
