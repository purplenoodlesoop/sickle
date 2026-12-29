import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

void main() {
  late Directory folder;

  setUp(() async => folder = await Directory.systemTemp.createTemp("profile"));
  tearDown(() => folder.delete(recursive: true));

  Future<Scope> openedAt(Directory directory) async {
    final scope = Scope()
      ..read(world)
      ..read(saved);
    await scope.fire(profileOpened, Profile(directory)).settled;
    return scope;
  }

  test("a new profile starts with one Space and is written at once", () async {
    final scope = await openedAt(folder);
    expect(scope.state.spaces.single.name, "Personal");
    expect(Profile(folder).file(ProfileFile.spaces).existsSync(), isTrue);
  });

  test("a change is saved and the profile reopens with it", () async {
    final scope = await openedAt(folder);
    await scope.fire(tabOpened, (
      tab: tab("a"),
      space: scope.state.spaces.single.id,
      select: true,
    )).settled;
    await scope.fire(profileFlushed, null).settled;
    final reopened = await openedAt(folder);
    expect(reopened.state.tab("a")?.url, url);
    expect(reopened.state.spaces.single.selected, "a");
  });

  test("a change is saved by itself shortly after", () async {
    final scope = await openedAt(folder);
    await scope.fire(tabOpened, (
      tab: tab("a"),
      space: scope.state.spaces.single.id,
      select: true,
    )).settled;
    await Future<void>.delayed(saveDelay * 2);
    final reopened = await openedAt(folder);
    expect(reopened.state.tab("a"), isNotNull);
  });

  test("only the files that changed are written", () async {
    final scope = await openedAt(folder);
    final settings = Profile(folder).file(ProfileFile.settings);
    final before = settings.lastModifiedSync();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await scope.fire(tabOpened, (
      tab: tab("a"),
      space: scope.state.spaces.single.id,
      select: true,
    )).settled;
    await scope.fire(profileFlushed, null).settled;
    expect(settings.lastModifiedSync(), before);
  });

  test(
    "the first write of a day keeps the previous file as a backup",
    () async {
      final scope = await openedAt(folder);
      await scope.fire(tabOpened, (
        tab: tab("a"),
        space: scope.state.spaces.single.id,
        select: true,
      )).settled;
      await scope.fire(profileFlushed, null).settled;
      final day = Profile.dayOf(DateTime.now());
      final backup = File("${folder.path}/backups/$day/spaces.json");
      expect(backup.existsSync(), isTrue);
      expect(backup.readAsStringSync(), isNot(contains('"a"')));
    },
  );
}
