import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/store/panel.dart";

part "shortcuts.freezed.dart";

@freezed
abstract class Binding with _$Binding {
  const factory Binding({
    required String action,
    String? key,
    @Default(false) bool command,
    @Default(false) bool option,
    @Default(false) bool shift,
    @Default(false) bool control,
  }) = _Binding;
}

final shortcutBound = Event<Binding>();

final shortcutsAsked = Event<void>();

final recordingStarted = Event<String?>();

final recording = Store<String?>.accum((ctx) {
  ctx
    ..on(recordingStarted).set((action) => action)
    ..on(shortcutBound).set((_) => null);
  return null;
});

final shortcuts = Store<IList<ShortcutView>>.accum((ctx) {
  Future<IList<ShortcutView>> load() async {
    try {
      return (await ctx.read(host).shortcuts()).toIList();
    } on Object catch (_) {
      return const IListConst([]);
    }
  }

  ctx
    ..on(shortcutsAsked).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(panel).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(shortcutBound).queue((binding) async* {
      await ctx
          .read(host)
          .bindShortcut(
            binding.action,
            binding.key,
            binding.command,
            binding.option,
            binding.shift,
            binding.control,
          );
      final awaited = await load();
      yield (_) => awaited;
    });
  shortcutsAsked(ctx);
  return const IListConst([]);
});
