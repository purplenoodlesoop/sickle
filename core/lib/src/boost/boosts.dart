import "dart:async";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/boost/boost.dart";
import "package:sickle_core/src/boost/boost_folder.dart";
import "package:sickle_core/src/profile/ids.dart";
import "package:sickle_core/src/profile/saving.dart";

typedef Boosts = ({BoostFolder? folder, IList<BoostFiles> all});

final boostSaved = Event<BoostFiles>();
final boostDeleted = Event<String>();
final boostImported = Event<String>();
final siteBoostWanted = Event<String>();
final zapAdded = Event<({String url, String selector})>();
final boostsChanged = Event<void>();

const boostsSettle = Duration(milliseconds: 300);

final boosts = Store<Boosts>.accum((ctx) {
  StreamSubscription<FileSystemEvent>? watching;

  Stream<Edit<Boosts>> reloaded(BoostFolder folder) async* {
    final awaited = await folder.load();
    yield (_) => (folder: folder, all: awaited);
  }

  Stream<Edit<Boosts>> changing(
    Future<void> Function(BoostFolder folder, IList<BoostFiles> all) change,
  ) async* {
    final folder = ctx.current.folder;
    if (folder == null) {
      return;
    }
    await change(folder, ctx.current.all);
    yield* reloaded(folder);
  }

  ctx
    ..on(profileOpened).queue((profile) async* {
      final folder = BoostFolder(Directory("${profile.directory.path}/boosts"));
      await folder.directory.create(recursive: true);
      await watching?.cancel();
      watching = folder.directory.watch().listen(
        (_) => ctx.fire(boostsChanged, null),
      );
      yield* reloaded(folder);
    })
    ..on(boostsChanged).restart((_) async* {
      await Future<void>.delayed(boostsSettle);
      final folder = ctx.current.folder;
      if (folder != null) {
        yield* reloaded(folder);
      }
    })
    ..on(
      boostSaved,
    ).queue((files) => changing((folder, _) => folder.save(files)))
    ..on(boostDeleted).queue((id) => changing((folder, _) => folder.delete(id)))
    ..on(boostImported).queue((bundle) {
      final files = BoostFolder.imported(bundle, id: Ids.fresh());
      return changing((folder, _) async {
        if (files != null) {
          await folder.save(files);
        }
      });
    })
    ..on(siteBoostWanted).queue(
      (url) => changing((folder, all) async {
        if (all.forSite(url) == null) {
          await folder.save(BoostFiles.forSite(url, id: Ids.fresh()));
        }
      }),
    )
    ..on(zapAdded).queue(
      (e) => changing((folder, all) async {
        final files =
            all.forSite(e.url) ?? BoostFiles.forSite(e.url, id: Ids.fresh());
        await folder.save(
          files.copyWith(
            manifest: files.manifest.copyWith(
              zaps: files.manifest.zaps.add(e.selector),
            ),
          ),
        );
      }),
    )
    ..on(ctx.dispose).parallel((_) async* {
      await watching?.cancel();
    });
  return (folder: null, all: const IListConst([]));
});

extension BoostLookup on IList<BoostFiles> {
  IList<BoostFiles> matching(String url) =>
      where((files) => files.manifest.matches(url)).toIList();

  BoostFiles? forSite(String url) =>
      where((files) => files.manifest.matches(url)).firstOrNull;

  BoostFiles? withId(String id) =>
      where((files) => files.manifest.id == id).firstOrNull;
}
