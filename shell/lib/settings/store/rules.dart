import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";

final rulesAsked = Event<void>();

final ruleSaved = Event<RuleView>();

final ruleDeleted = Event<String>();

final ruleEdited = Event<RuleView?>();

final editingRule = Store<RuleView?>.accum((ctx) {
  ctx
    ..on(ruleEdited).set((rule) => rule)
    ..on(ruleSaved).set((_) => null);
  return null;
});

final rules = Store<IList<RuleView>>.accum((ctx) {
  Future<IList<RuleView>> load() async {
    try {
      return (await ctx.read(host).rules()).toIList();
    } on Object catch (_) {
      return const IListConst([]);
    }
  }

  ctx
    ..on(rulesAsked).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(ruleSaved).queue((rule) async* {
      await ctx.read(host).saveRule(rule);
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(ruleDeleted).queue((id) async* {
      await ctx.read(host).deleteRule(id);
      final awaited = await load();
      yield (_) => awaited;
    });
  rulesAsked(ctx);
  return const IListConst([]);
});
