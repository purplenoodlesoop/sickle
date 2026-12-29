import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/update/model/standing.dart";
import "package:sickle_core/sickle_core.dart" as core;

enum Hold { prompt, peek, elsewhere }

final held = Event<({Hold by, bool on})>();

final holds = Store<ISet<Hold>>.accum((ctx) {
  ctx
      .on(held)
      .set(
        (now) => now.on ? ctx.current.add(now.by) : ctx.current.remove(now.by),
      );
  return const ISetConst({});
});

final phoneStanding = Store<Standing>.derive((ctx) {
  final facts = core.nativeFacts(ctx);
  final pages = facts.pages.values;
  return Standing(
    busy: facts.playing.isNotEmpty || holds(ctx).isNotEmpty,
    privateTabs: core
        .world(ctx)
        .spaces
        .where((space) => space.isPrivate)
        .expand((space) => space.tabs)
        .length,
    typedPages: pages.where((page) => page.typed).length,
    capturingPages: pages.where((page) => page.capturing).length,
  );
});
