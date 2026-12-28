import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../config.dart';
import '../db/database.dart';

/// Copies the database while the server runs, checks the copy, then copies
/// the files it refers to. Stored files never change, so each is copied once.
class BackupService {
  BackupService(this.db, this.config, this.clock);
  final ServerDatabase db;
  final ServerConfig config;
  final DateTime Function() clock;

  static final _name = RegExp(r'^cordeau-\d{8}-\d{6}\.sqlite$');

  Future<File> run() async {
    final folder = config.backupDirectory..createSync(recursive: true);
    final stamp = clock()
        .toUtc()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(RegExp('[-:]'), '')
        .replaceFirst('T', '-');
    final target = File(p.join(folder.path, 'cordeau-$stamp.sqlite'));
    final draft = File('${target.path}.part');
    if (draft.existsSync()) draft.deleteSync();
    await db.customStatement('VACUUM INTO ?', [draft.path]);
    _check(draft);
    draft.renameSync(target.path);
    await _copyFiles(folder);
    _prune(folder);
    return target;
  }

  static void _check(File file) {
    loadSystemSqlite();
    final copy = sqlite.sqlite3.open(file.path, mode: sqlite.OpenMode.readOnly);
    try {
      final result = copy.select('PRAGMA integrity_check').first.values.first;
      if (result != 'ok') throw StateError('Backup is damaged: $result');
    } finally {
      copy.dispose();
    }
  }

  Future<void> _copyFiles(Directory folder) async {
    final source = config.filesDirectory;
    if (!source.existsSync()) return;
    await for (final entry in source.list(recursive: true)) {
      if (entry is! File || entry.path.endsWith('.part')) continue;
      final copy = File(p.join(
          folder.path, 'files', p.relative(entry.path, from: source.path)));
      if (copy.existsSync() && copy.lengthSync() == entry.lengthSync()) {
        continue;
      }
      copy.parent.createSync(recursive: true);
      await entry.copy('${copy.path}.part');
      await File('${copy.path}.part').rename(copy.path);
    }
  }

  void _prune(Directory folder) {
    final copies = folder
        .listSync()
        .whereType<File>()
        .where((f) => _name.hasMatch(p.basename(f.path)))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in copies.skip(config.backupsKept)) {
      old.deleteSync();
    }
  }

  /// Puts [backup] in place of the current data. The server must be stopped.
  /// The data it replaces is set aside, not erased.
  static void restore(File backup, ServerConfig config) {
    _check(backup);
    final database = config.databaseFile;
    final aside = '.replaced-${DateTime.now().millisecondsSinceEpoch}';
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('${database.path}$suffix');
      if (file.existsSync()) file.renameSync('${file.path}$aside');
    }
    database.parent.createSync(recursive: true);
    backup.copySync(database.path);
    final files = Directory(p.join(backup.parent.path, 'files'));
    if (!files.existsSync()) return;
    for (final entry in files.listSync(recursive: true).whereType<File>()) {
      final target = File(p.join(config.filesDirectory.path,
          p.relative(entry.path, from: files.path)));
      if (!target.existsSync()) {
        target.parent.createSync(recursive: true);
        entry.copySync(target.path);
      }
    }
  }
}
