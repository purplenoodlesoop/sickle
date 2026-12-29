import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";

final customRulesAsked = Event<void>();

final customRulesSaved = Event<String>();

final customRules = Store<String>.accum((ctx) {
  Future<String> load() async {
    try {
      return await ctx.read(host).customRules();
    } on Object catch (_) {
      return "";
    }
  }

  ctx
    ..on(customRulesAsked).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(customRulesSaved).queue((text) async* {
      await ctx.read(host).setCustomRules(text);
      yield (_) => text;
    });
  customRulesAsked(ctx);
  return "";
});
