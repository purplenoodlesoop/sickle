import "dart:isolate";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/browser/stores.dart";
import "package:sickle_core/src/browser/tab_events.dart";
import "package:sickle_core/src/profile/ids.dart";
import "package:sickle_core/src/profile/profile.dart";
import "package:sickle_core/src/state/state.dart";

typedef Saved = ({
  Profile? profile,
  IMap<ProfileFile, String> written,
  IMap<ProfileFile, List<Object?>> sources,
});

bool _same(List<Object?>? a, List<Object?> b) =>
    a != null &&
    a.length == b.length &&
    a.indexed.every((step) => identical(step.$2, b[step.$1]));

/// The texts of the given files, encoded on another isolate: the history alone
/// takes tens of milliseconds, which on the main thread stalls every frame.
Future<Map<ProfileFile, String>> _encoded(
  List<ProfileFile> kinds,
  State state,
) {
  final persisted = state.persisted;
  return Isolate.run(
    () => {for (final kind in kinds) kind: Profile.encodedOf(kind, persisted)},
  );
}

final profileOpened = Event<Profile>();

final profileFlushed = Event<void>();

const saveDelay = Duration(milliseconds: 400);

final saved = Store<Saved>.accum((ctx) {
  /// It ends at the yield when the scope has ended meanwhile, and does not wait
  /// for the writing, during which another change has to be noticed.
  void soon<T>(Store<T> concern) => ctx.on(concern).drop((_) async* {
    await Future<void>.delayed(saveDelay);
    yield (now) => now;
    ctx.fire(profileFlushed, null);
  });

  ctx
    ..on(profileOpened).queue((profile) async* {
      final fresh = profile.isEmpty;
      final state = await profile.load(Ids.fresh);
      final next = (
        profile: profile,
        written: fresh
            ? const IMapConst<ProfileFile, String>({})
            : (await _encoded(ProfileFile.values, state)).lock,
        sources: fresh
            ? const IMapConst<ProfileFile, List<Object?>>({})
            : {
                for (final kind in ProfileFile.values)
                  kind: Profile.sourcesOf(kind, state),
              }.lock,
      );
      yield (_) => next;
      await ctx.fire(stateLoaded, state).settled;
      await ctx.fire(profileFlushed, null).settled;
    })
    ..on(profileFlushed).queue((_) async* {
      final profile = ctx.current.profile;
      if (profile == null) {
        return;
      }
      final state = ctx.read(world);
      final sources = ctx.current.sources;
      var written = ctx.current.written;
      final sourced = {
        for (final kind in ProfileFile.values)
          kind: Profile.sourcesOf(kind, state),
      };
      final changed = [
        for (final kind in ProfileFile.values)
          if (!_same(sources[kind], sourced[kind]!)) kind,
      ];
      if (changed.isEmpty) {
        return;
      }
      final texts = await _encoded(changed, state);
      for (final kind in changed) {
        final text = texts[kind]!;
        if (written[kind] != text) {
          await profile.write(kind, text);
          written = written.add(kind, text);
        }
      }
      yield (_) => (
        profile: profile,
        written: written,
        sources: sources.addMap(sourced),
      );
    });
  soon(spaces);
  soon(favorites);
  soon(archive);
  soon(history);
  soon(settings);
  soon(session);
  soon(shortcuts);
  soon(rules);
  return (
    profile: null,
    written: const IMapConst({}),
    sources: const IMapConst({}),
  );
});
