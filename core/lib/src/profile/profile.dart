import "dart:convert";
import "dart:io";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/profile/swift_json.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/settings/settings.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/tab.dart";

enum ProfileFile {
  spaces,
  favorites,
  archive,
  history,
  settings,
  session,
  shortcuts,
  rules;

  String get fileName => "$name.json";
}

class Profile {
  const Profile(this.directory);

  final Directory directory;

  static const backupDays = 7;

  File file(ProfileFile kind) => File("${directory.path}/${kind.fileName}");

  Directory get backups => Directory("${directory.path}/backups");

  bool get isEmpty => !file(ProfileFile.spaces).existsSync();

  Future<State> load(String Function() freshId) async {
    if (isEmpty) {
      return State.initial(freshId());
    }
    return State(
      spaces: await _list(ProfileFile.spaces, Space.fromJson),
      favorites: await _list(ProfileFile.favorites, Tab.fromJson),
      archive: await _list(ProfileFile.archive, ArchivedTab.fromJson),
      history: await _list(ProfileFile.history, HistoryEntry.fromJson),
      settings:
          await _object(ProfileFile.settings, Settings.fromJson) ??
          Settings.standard,
      session:
          await _object(ProfileFile.session, Session.fromJson) ?? Session.empty,
      shortcuts: await _shortcuts(),
      rules: await _list(ProfileFile.rules, Rule.fromJson),
    );
  }

  static String textOf(ProfileFile kind, State state) =>
      encodedOf(kind, state.persisted);

  /// The file's text from a state already stripped of what is not persisted.
  static String encodedOf(ProfileFile kind, State persisted) =>
      SwiftJson.encode(jsonDecode(jsonEncode(jsonOf(kind, persisted))));

  /// The parts of the state a file is written from: while each is the same
  /// object as at the last write, the file's text cannot have changed.
  static List<Object?> sourcesOf(ProfileFile kind, State state) =>
      switch (kind) {
        ProfileFile.spaces => [state.spaces],
        ProfileFile.favorites => [state.favorites],
        ProfileFile.archive => [state.archive],
        ProfileFile.history => [state.history],
        ProfileFile.settings => [state.settings],
        ProfileFile.session => [state.session, state.spaces],
        ProfileFile.shortcuts => [state.shortcuts],
        ProfileFile.rules => [state.rules],
      };

  static Object? jsonOf(ProfileFile kind, State state) => switch (kind) {
    ProfileFile.spaces => state.spaces.map((s) => s.toJson()).toList(),
    ProfileFile.favorites => state.favorites.map((t) => t.toJson()).toList(),
    ProfileFile.archive => state.archive.map((a) => a.toJson()).toList(),
    ProfileFile.history => state.history.map((h) => h.toJson()).toList(),
    ProfileFile.settings => state.settings.toJson(),
    ProfileFile.session => state.session.toJson(),
    ProfileFile.shortcuts => state.shortcuts.unlock.map(
      (key, combo) => MapEntry(key, combo.toJson()),
    ),
    ProfileFile.rules => state.rules.map((r) => r.toJson()).toList(),
  };

  Future<void> write(ProfileFile kind, String text, {DateTime? at}) async {
    await directory.create(recursive: true);
    await _backUp(kind, at ?? DateTime.now());
    await _write(file(kind), text);
  }

  Future<void> save(State state, {DateTime? at}) async {
    for (final kind in ProfileFile.values) {
      await write(kind, textOf(kind, state), at: at);
    }
  }

  Future<void> _write(File target, String contents) async {
    final temporary = File("${target.path}.writing");
    await temporary.writeAsString(contents, flush: true);
    await temporary.rename(target.path);
  }

  Future<void> _backUp(ProfileFile kind, DateTime at) async {
    final source = file(kind);
    if (!source.existsSync()) {
      return;
    }
    final folder = Directory("${backups.path}/${dayOf(at)}");
    final target = File("${folder.path}/${kind.fileName}");
    if (target.existsSync()) {
      return;
    }
    await folder.create(recursive: true);
    await source.copy(target.path);
    await _prune(at.subtract(const Duration(days: backupDays)));
  }

  Future<void> _prune(DateTime cutoff) async {
    final keep = dayOf(cutoff);
    await for (final entry in backups.list()) {
      final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (name.compareTo(keep) < 0) {
        await entry.delete(recursive: true);
      }
    }
  }

  static String dayOf(DateTime at) {
    final local = at.toLocal();
    String two(int n) => n.toString().padLeft(2, "0");
    final year = local.year.toString().padLeft(4, "0");
    return "$year-${two(local.month)}-${two(local.day)}";
  }

  Future<Object?> _json(ProfileFile kind) async {
    final source = file(kind);
    if (!source.existsSync()) {
      return null;
    }
    try {
      return jsonDecode(await source.readAsString());
    } on FormatException {
      return null;
    }
  }

  Future<IList<T>> _list<T>(
    ProfileFile kind,
    T Function(Map<String, Object?>) decode,
  ) async {
    final json = await _json(kind);
    if (json is! List<Object?>) {
      return const IListConst([]);
    }
    return json.cast<Map<String, Object?>>().map(decode).toIList();
  }

  Future<T?> _object<T>(
    ProfileFile kind,
    T Function(Map<String, Object?>) decode,
  ) async {
    final json = await _json(kind);
    return json is Map<String, Object?> ? decode(json) : null;
  }

  Future<IMap<String, KeyCombo>> _shortcuts() async {
    final json = await _json(ProfileFile.shortcuts);
    if (json is! Map<String, Object?>) {
      return const IMapConst({});
    }
    return json
        .map(
          (key, value) =>
              MapEntry(key, KeyCombo.fromJson(value! as Map<String, Object?>)),
        )
        .lock;
  }
}
