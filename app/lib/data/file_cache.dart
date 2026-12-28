import 'dart:io';

import 'package:path/path.dart' as p;

import 'api_client.dart';

/// Named copies handed to other apps, which cannot read the cache itself.
/// Erased when the person signs out.
Directory get handoverFolder =>
    Directory(p.join(Directory.systemTemp.path, 'ouverture'));

/// Plans, documents and photos kept on the device, by file identifier.
/// Stored files never change on the server, so a cached one is always right.
class FileCache {
  FileCache(this.folder);
  final Directory folder;
  final _running = <String, Future<File>>{};

  File at(String fileId) => File(p.join(folder.path, fileId));

  Future<File> fetch(ApiClient api, String fileId) {
    final file = at(fileId);
    if (file.existsSync()) return Future.value(file);
    return _running[fileId] ??= api
        .download('/v1/files/$fileId', file)
        .then((_) => file)
        // A block, not an arrow: remove() returns this very future, and
        // whenComplete would wait for it, hence for itself.
        .whenComplete(() {
      _running.remove(fileId);
    });
  }

  /// Keeps a copy of a file picked on this device until, and after, it is
  /// sent.
  Future<void> adopt(String fileId, File source) async {
    await folder.create(recursive: true);
    await source.copy(at(fileId).path);
  }

  Future<void> forget(Iterable<String> fileIds) async {
    for (final id in fileIds) {
      final file = at(id);
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> clear() async {
    for (final place in [folder, handoverFolder]) {
      if (await place.exists()) await place.delete(recursive: true);
    }
  }
}
