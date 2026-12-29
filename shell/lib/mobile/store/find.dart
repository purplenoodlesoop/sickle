import "package:caffeine/caffeine.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/mobile_host.dart";

typedef FindQuery = ({String query, bool backwards, bool matchCase});

final findOpened = Event<void>();

final findClosed = Event<void>();

final findSearched = Event<FindQuery>();

final finding = Store<bool>.accum((ctx) {
  ctx
    ..on(findOpened).set((_) => true)
    ..on(findClosed).set((_) => false);
  return false;
});

final found = Store<Found?>.accum((ctx) {
  ctx
    ..on(findSearched).restart((query) async* {
      final host = ctx.read(mobileHost);
      final tab = host.runtime.shownTab;
      if (tab == null) {
        yield (_) => null;
        return;
      }
      try {
        final awaited = await host.pages.find(
          tab,
          query.query,
          query.backwards,
          query.matchCase,
        );
        yield (_) => awaited;
      } on Object catch (_) {
        yield (_) => null;
      }
    })
    ..on(findClosed).parallel((_) async* {
      final host = ctx.read(mobileHost);
      if (host.runtime.shownTab case final tab?) {
        await host.pages.findClear(tab);
      }
      yield (_) => null;
    });
  return null;
});
