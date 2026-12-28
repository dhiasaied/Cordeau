import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'local_database.g.dart';

/// Where a record stands between this device and the server.
enum LocalState { synced, waiting, conflict }

/// The device's copy of a shared record.
@DataClassName('LocalRecord')
@TableIndex(name: 'records_project', columns: {#projectId, #type})
class Records extends Table {
  /// `EntityType.name`.
  TextColumn get type => text()();
  TextColumn get id => text()();
  TextColumn get projectId => text()();

  /// Last state received from the server; null while the record exists only
  /// on this device.
  TextColumn get base => text().nullable()();

  /// What the screens show: [base] with the waiting changes on top.
  TextColumn get data => text()();
  TextColumn get state => textEnum<LocalState>()();

  @override
  Set<Column> get primaryKey => {type, id};
}

enum OutboxState {
  /// To be sent at the next synchronisation.
  waiting,

  /// Somebody else changed the same field: a person has to choose.
  conflict,

  /// Refused by the server, kept until it has been read.
  rejected,
}

/// Writes prepared on this device, in the order they were made.
@DataClassName('OutboxEntry')
class Outbox extends Table {
  IntColumn get position => integer().autoIncrement()();
  TextColumn get operationId => text().unique()();
  TextColumn get kind => text()();
  TextColumn get type => text()();
  TextColumn get entityId => text()();
  TextColumn get projectId => text()();
  IntColumn get baseRev => integer()();
  TextColumn get data => text()();
  TextColumn get createdAt => text()();

  /// A photo to upload before the operation itself.
  TextColumn get fileId => text().nullable()();
  TextColumn get fileName => text().nullable()();
  TextColumn get state =>
      textEnum<OutboxState>().withDefault(const Constant('waiting'))();
  TextColumn get message => text().nullable()();
  TextColumn get conflictingFields => text().nullable()();
}

/// How far each site has been received.
@DataClassName('SiteCursor')
class SiteCursors extends Table {
  TextColumn get projectId => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {projectId};
}

@DataClassName('Notice')
class Notices extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get createdAt => text()();
  TextColumn get readAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Records, Outbox, SiteCursors, Notices])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  factory LocalDatabase.open(File file) =>
      LocalDatabase(NativeDatabase.createInBackground(file,
          setup: (db) => db.execute('PRAGMA journal_mode = WAL')));

  @override
  int get schemaVersion => 1;
}
