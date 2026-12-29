import "dart:convert";
import "dart:io";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/boost/boost.dart";
import "package:sickle_core/src/profile/swift_json.dart";

class BoostFolder {
  const BoostFolder(this.directory);

  final Directory directory;

  Future<IList<BoostFiles>> load() async {
    if (!directory.existsSync()) {
      return const IListConst([]);
    }
    final found = <BoostFiles>[];
    await for (final entry in directory.list()) {
      if (entry is! Directory) {
        continue;
      }
      final files = await _read(entry);
      if (files != null) {
        found.add(files);
      }
    }
    found.sort(
      (a, b) => a.manifest.name.toLowerCase().compareTo(
        b.manifest.name.toLowerCase(),
      ),
    );
    return found.lock;
  }

  Future<BoostFiles?> _read(Directory folder) async {
    final manifest = File("${folder.path}/manifest.json");
    if (!manifest.existsSync()) {
      return null;
    }
    try {
      final json = jsonDecode(await manifest.readAsString());
      return BoostFiles(
        manifest: Boost.fromJson(json as Map<String, Object?>),
        css: await _text(File("${folder.path}/style.css")),
        script: await _text(File("${folder.path}/script.js")),
      );
    } on FormatException {
      return null;
    }
  }

  Future<String> _text(File file) async =>
      file.existsSync() ? await file.readAsString() : "";

  Future<void> save(BoostFiles files) async {
    final folder = Directory("${directory.path}/${files.manifest.id}");
    await folder.create(recursive: true);
    final manifest = jsonDecode(jsonEncode(files.manifest.toJson()));
    await File(
      "${folder.path}/manifest.json",
    ).writeAsString(SwiftJson.encode(manifest), flush: true);
    await File(
      "${folder.path}/style.css",
    ).writeAsString(files.css, flush: true);
    await File(
      "${folder.path}/script.js",
    ).writeAsString(files.script, flush: true);
  }

  Future<void> delete(String id) async {
    final folder = Directory("${directory.path}/$id");
    if (folder.existsSync()) {
      await folder.delete(recursive: true);
    }
  }

  static String exported(BoostFiles files) =>
      SwiftJson.encode(jsonDecode(jsonEncode(files.toJson())));

  static BoostFiles? imported(String bundle, {required String id}) {
    try {
      final json = jsonDecode(bundle) as Map<String, Object?>;
      final files = BoostFiles.fromJson(json);
      return files.copyWith(manifest: files.manifest.copyWith(id: id));
    } on Object {
      return null;
    }
  }
}
