import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/mobile/bridge/page.g.dart";

typedef PendingPrompt = ({Prompt prompt, Completer<PromptAnswer> done});

final promptAsked = Event<PendingPrompt>();

final promptAnswered = Event<PromptAnswer>();

final prompts = Store<IList<PendingPrompt>>.accum((ctx) {
  ctx
    ..on(promptAsked).set((pending) => ctx.current.add(pending))
    ..on(promptAnswered).queue((answer) async* {
      final first = ctx.current.firstOrNull;
      if (first == null) {
        return;
      }
      if (!first.done.isCompleted) {
        first.done.complete(answer);
      }
      yield (now) => now.removeAt(0);
    });
  return const IListConst([]);
});

final shownPrompt = Store<Prompt?>.derive(
  (s) => prompts(s).firstOrNull?.prompt,
);

extension Answering on Scope {
  Future<PromptAnswer> ask(Prompt prompt) async {
    final done = Completer<PromptAnswer>();
    await fire(promptAsked, (prompt: prompt, done: done)).settled;
    return done.future;
  }

  Future<void> answer({
    required bool confirmed,
    List<String> chosen = const [],
    String? value,
    String? user,
    String? password,
  }) => fire(
    promptAnswered,
    PromptAnswer(
      confirmed: confirmed,
      chosen: chosen,
      value: value,
      user: user,
      password: password,
    ),
  ).settled;
}
