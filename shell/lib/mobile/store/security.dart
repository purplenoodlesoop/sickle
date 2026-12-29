import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

final pageSecured = Event<({String tab, bool secure})>();

final insecureTabs = Store<ISet<String>>.accum((ctx) {
  ctx
      .on(pageSecured)
      .set(
        (change) => change.secure
            ? ctx.current.remove(change.tab)
            : ctx.current.add(change.tab),
      );
  return const ISetConst({});
});
