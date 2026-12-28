import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:uuid/uuid.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Users,
  Sessions,
  Projects,
  Members,
  Invitations,
  Tasks,
  Interventions,
  StoredFiles,
  Documents,
  Observations,
  Notifications,
  Changes,
  AppliedOperations,
  DocumentVersions,
  CorrectiveActions,
  JournalEntries,
  Photos,
  Visits,
  Meetings,
  Comments,
])
class ServerDatabase extends _$ServerDatabase {
  ServerDatabase(super.executor);

  factory ServerDatabase.open(File file) {
    file.parent.createSync(recursive: true);
    return ServerDatabase(NativeDatabase.createInBackground(
      file,
      isolateSetup: loadSystemSqlite,
      setup: configureConnection,
    ));
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) => transaction(() async {
          if (from < 2) await _toCompleteVersion(m);
        }),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}

extension on ServerDatabase {
  /// Version 2 adds field records and the versions of documents. The file a
  /// document had so far becomes its version 1.
  Future<void> _toCompleteVersion(Migrator m) async {
    for (final table in <TableInfo<Table, dynamic>>[
      documentVersions,
      correctiveActions,
      journalEntries,
      photos,
      visits,
      meetings,
      comments,
    ]) {
      await m.createTable(table);
    }
    for (final index in [
      documentVersionsSync,
      correctiveActionsSync,
      journalEntriesSync,
      photosSync,
      visitsSync,
      meetingsSync,
      commentsSync,
    ]) {
      await m.createIndex(index);
    }
    final existing = await customSelect(
            'SELECT id, project_id, file_id, created_by, created_at '
            'FROM documents ORDER BY project_id, seq')
        .get();
    for (final document in existing) {
      final project = document.read<String>('project_id');
      // Takes a place in the site's stream, so that devices receive it.
      await customStatement(
          'UPDATE projects SET last_seq = last_seq + 1 WHERE id = ?',
          [project]);
      await customStatement(
        'INSERT INTO document_versions (id, project_id, created_by, '
        'created_at, updated_at, rev, seq, document_id, number, file_id, visa) '
        'SELECT ?, ?, ?, ?, ?, 1, last_seq, ?, 1, ?, ? FROM projects WHERE id = ?',
        [
          const Uuid().v4(),
          project,
          document.read<String>('created_by'),
          document.read<String>('created_at'),
          document.read<String>('created_at'),
          document.read<String>('id'),
          document.read<String>('file_id'),
          'enAttente',
          project,
        ],
      );
    }
  }
}

void configureConnection(sqlite.Database db) {
  db.execute('PRAGMA journal_mode = WAL');
  // A site record must survive a power cut, not only a crash.
  db.execute('PRAGMA synchronous = FULL');
  db.execute('PRAGMA busy_timeout = 5000');
}

/// Uses the SQLite that ships with Windows when no `sqlite3.dll` is
/// installed. Linux and macOS find the system library by themselves.
void loadSystemSqlite() {
  open.overrideFor(OperatingSystem.windows, () {
    try {
      return DynamicLibrary.open('sqlite3.dll');
    } on ArgumentError {
      return DynamicLibrary.open('winsqlite3.dll');
    }
  });
}
