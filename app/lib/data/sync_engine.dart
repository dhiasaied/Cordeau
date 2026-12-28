import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'api_client.dart';
import 'file_cache.dart';
import 'local_database.dart';

/// A file picked on the device, to be sent with a record.
class LocalFile {
  const LocalFile(this.file, this.name);
  final File file;
  final String name;
}

@immutable
class SyncStatus {
  const SyncStatus({
    this.running = false,
    this.offline = false,
    this.lastSuccess,
    this.error,
  });
  final bool running;
  final bool offline;
  final DateTime? lastSuccess;
  final String? error;
}

/// Keeps the device and the server in step.
///
/// Field entry (journal, photos, observations, task status) is written to the
/// device first and queued; everything else needs the server and is sent at
/// once. In both cases the server has the last word.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    required this.files,
    required this.userId,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final LocalDatabase db;
  final ApiClient api;
  final FileCache files;
  final String userId;
  final DateTime Function() clock;
  final status = ValueNotifier(const SyncStatus());

  Future<void>? _running;
  bool _again = false;
  bool _closed = false;

  // --- Reading -----------------------------------------------------------

  Future<Json?> read(EntityType type, String id) async {
    final record = await _record(type.name, id);
    return record == null ? null : _decode(record.data);
  }

  Future<LocalRecord?> _record(String type, String id) => (db.select(db.records)
        ..where((r) => r.type.equals(type) & r.id.equals(id)))
      .getSingleOrNull();

  Future<Access?> accessOn(String projectId) async {
    final rows = await (db.select(db.records)
          ..where((r) =>
              r.projectId.equals(projectId) &
              r.type.equals(EntityType.member.name)))
        .get();
    for (final row in rows) {
      final json = _decode(row.data);
      if (json['userId'] == userId && json['deletedAt'] == null) {
        return Access(userId: userId, role: Member(json).role);
      }
    }
    return null;
  }

  // --- Writing -----------------------------------------------------------

  /// Creates a record and returns its identifier.
  Future<String> create(EntityType type, String projectId, Json data,
      {String? id, LocalFile? file}) async {
    final fields = {...data};
    final fileId = file == null ? null : const Uuid().v4();
    if (fileId != null) fields['fileId'] = fileId;
    final operation = Operation(
      id: const Uuid().v4(),
      kind: OperationKind.create,
      type: type,
      entityId: id ?? const Uuid().v4(),
      projectId: projectId,
      data: fields,
    );
    final access = await accessOn(projectId);
    final refusal = access == null ? null : refuseCreate(access, type, fields);
    if (refusal != null) throw ApiFailure(403, refusal);
    final errors = validateFields(type, fields, creating: true)
      ..addAll(validateRecord(type, fields));
    if (errors.isNotEmpty) {
      throw ApiFailure(422, errors.values.first, fields: errors);
    }
    if (file != null) await files.adopt(fileId!, file.file);
    if (worksOffline(type, OperationKind.create, fields)) {
      await _enqueue(operation, fileId: fileId, fileName: file?.name);
    } else {
      try {
        if (file != null) {
          await api.upload(projectId, fileId!, file.name, files.at(fileId));
        }
        await _sendNow(operation);
      } catch (_) {
        if (fileId != null) await files.forget([fileId]);
        rethrow;
      }
    }
    return operation.entityId;
  }

  Future<void> update(EntityType type, Json row, Json changes) async {
    final id = row['id'] as String;
    // The copy a form was opened with may have aged: compare with today's.
    final current = await read(type, id) ?? row;
    final fields = {
      for (final MapEntry(:key, :value) in changes.entries)
        if (current[key] != value) key: value,
    };
    if (fields.isEmpty) return;
    final projectId = (row['projectId'] ?? id) as String;
    final access = await accessOn(projectId);
    final refusal =
        access == null ? null : refuseUpdate(access, type, current, fields);
    if (refusal != null) throw ApiFailure(403, refusal);
    final errors = validateFields(type, fields, creating: false)
      ..addAll(validateRecord(
          type, {...current, ...completeChanges(type, current, fields)}));
    if (errors.isNotEmpty) {
      throw ApiFailure(422, errors.values.first, fields: errors);
    }
    final operation = Operation(
      id: const Uuid().v4(),
      kind: OperationKind.update,
      type: type,
      entityId: id,
      projectId: projectId,
      // What the author was looking at, not what arrived since.
      baseRev: row['rev'] as int? ?? 0,
      data: fields,
    );
    if (worksOffline(type, OperationKind.update, fields)) {
      await _enqueue(operation);
    } else {
      await _sendNow(operation);
    }
  }

  Future<void> delete(EntityType type, Json row) => _sendNow(Operation(
        id: const Uuid().v4(),
        kind: OperationKind.delete,
        type: type,
        entityId: row['id'] as String,
        projectId: row['projectId'] as String,
        baseRev: row['rev'] as int? ?? 0,
      ));

  Future<void> _sendNow(Operation operation) async {
    final outcome = (await _post([operation])).single;
    final row = outcome.row;
    if (row != null) {
      await _store(operation.type, row);
    }
    if (!outcome.succeeded) {
      throw ApiFailure(
          outcome.status == OutcomeStatus.conflict ? 409 : 422,
          outcome.status == OutcomeStatus.conflict
              ? 'Modifié entre-temps par une autre personne. '
                  'La version à jour est affichée : vérifiez, puis recommencez.'
              : outcome.message ?? 'Demande refusée.',
          fields: outcome.errors ?? const {});
    }
    unawaited(sync());
  }

  Future<List<Outcome>> _post(List<Operation> operations) async {
    final answer = await api.post('/v1/operations', {'operations': operations});
    return [
      for (final outcome in answer['outcomes'] as List)
        Outcome.fromJson(outcome as Json),
    ];
  }

  Future<void> _enqueue(Operation operation,
      {String? fileId, String? fileName}) async {
    await db.transaction(() async {
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            operationId: operation.id,
            kind: operation.kind.name,
            type: operation.type.name,
            entityId: operation.entityId,
            projectId: operation.projectId,
            baseRev: operation.baseRev,
            data: jsonEncode(operation.data),
            createdAt: clock().toUtc().toIso8601String(),
            fileId: Value(fileId),
            fileName: Value(fileName),
          ));
      await _recompute(
          operation.type.name, operation.entityId, operation.projectId);
    });
    unawaited(sync());
  }

  // --- Synchronising -----------------------------------------------------

  /// Sends what waits, then receives what changed. Calls made meanwhile are
  /// answered by one more round.
  Future<void> sync() {
    if (_closed) return Future.value();
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      _set(SyncStatus(running: true, lastSuccess: status.value.lastSuccess));
      try {
        await _push();
        await _pull();
        _set(SyncStatus(lastSuccess: clock()));
      } on OfflineFailure {
        _set(SyncStatus(offline: true, lastSuccess: status.value.lastSuccess));
        return;
      } on Object catch (error) {
        if (error is! ApiFailure && error is! SessionEnded && !_closed) {
          FlutterError.reportError(FlutterErrorDetails(
              exception: error,
              library: 'cordeau',
              context: ErrorDescription('while synchronising')));
        }
        _set(SyncStatus(
            error: failureText(error), lastSuccess: status.value.lastSuccess));
        return;
      }
    } while (_again && !_closed);
  }

  void _set(SyncStatus next) {
    if (!_closed) status.value = next;
  }

  Future<void> _push() async {
    while (!_closed) {
      final waiting = await (db.select(db.outbox)
            ..where((o) => o.state.equalsValue(OutboxState.waiting))
            ..orderBy([(o) => OrderingTerm.asc(o.position)])
            ..limit(20))
          .get();
      if (waiting.isEmpty) return;

      final ready = <OutboxEntry>[];
      for (final entry in waiting) {
        if (entry.fileId case final fileId?) {
          try {
            await api.upload(
                entry.projectId, fileId, entry.fileName!, files.at(fileId));
          } on ApiFailure catch (failure) {
            // 5xx is the server's trouble, not the photo's: try again later.
            if (failure.status >= 500 || failure.status == 429) rethrow;
            await _refuse(entry, failure.message);
            continue;
          } on FileSystemException {
            await _refuse(entry, "Le fichier n'est plus sur cet appareil.");
            continue;
          }
        }
        ready.add(entry);
      }
      if (ready.isEmpty) continue;
      final outcomes =
          await _post([for (final entry in ready) _operation(entry)]);
      final byId = {for (final o in outcomes) o.operationId: o};
      for (final entry in ready) {
        await _settle(entry, byId[entry.operationId]!);
      }
    }
  }

  static Operation _operation(OutboxEntry entry) => Operation(
        id: entry.operationId,
        kind: OperationKind.values.byName(entry.kind),
        type: EntityType.values.byName(entry.type),
        entityId: entry.entityId,
        projectId: entry.projectId,
        baseRev: entry.baseRev,
        data: _decode(entry.data),
      );

  Future<void> _settle(OutboxEntry entry, Outcome outcome) =>
      db.transaction(() async {
        if (outcome.succeeded) {
          await _remove(entry);
        } else {
          await _mark(
              entry,
              outcome.status == OutcomeStatus.conflict
                  ? OutboxState.conflict
                  : OutboxState.rejected,
              outcome.message,
              outcome.conflictingFields);
        }
        if (outcome.row case final row?) {
          await _store(EntityType.values.byName(entry.type), row);
        } else {
          await _recompute(entry.type, entry.entityId, entry.projectId);
        }
      });

  Future<void> _refuse(OutboxEntry entry, String message) =>
      db.transaction(() async {
        await _mark(entry, OutboxState.rejected, message, const []);
        await _recompute(entry.type, entry.entityId, entry.projectId);
      });

  Future<void> _mark(OutboxEntry entry, OutboxState state, String? message,
          List<String> fields) =>
      (db.update(db.outbox)..where((o) => o.position.equals(entry.position)))
          .write(OutboxCompanion(
              state: Value(state),
              message: Value(message),
              conflictingFields: Value(jsonEncode(fields))));

  Future<void> _remove(OutboxEntry entry) =>
      (db.delete(db.outbox)..where((o) => o.position.equals(entry.position)))
          .go();

  Future<void> _pull() async {
    final cursors = {
      for (final c in await db.select(db.siteCursors).get())
        c.projectId: c.position,
    };
    final answer = await api.post('/v1/sync', {'cursors': cursors});
    if (_closed) return;
    final sites = (answer['projects'] as List).cast<Json>();
    final present = {
      for (final site in sites) (site['project'] as Json)['id'] as String,
    };
    final orphaned = <String>[];
    await db.transaction(() async {
      final gone = cursors.keys.where((id) => !present.contains(id));
      for (final id in gone) {
        orphaned.addAll(await _forgetSite(id));
      }
      for (final site in sites) {
        await _receiveSite(site);
      }
      await db.delete(db.notices).go();
      await db.batch((batch) => batch.insertAll(db.notices, [
            for (final notice in (answer['notifications'] as List).cast<Json>())
              Notice.fromJson(notice),
          ]));
    });
    await files.forget(orphaned);
  }

  Future<void> _receiveSite(Json site) async {
    final project = site['project'] as Json;
    final id = project['id'] as String;
    if (site['full'] == true) {
      // Start again, but keep what exists only here.
      await (db.delete(db.records)
            ..where((r) => r.projectId.equals(id) & r.base.isNotNull()))
          .go();
    }
    await _store(EntityType.project, project);
    for (final MapEntry(key: name, value: rows)
        in (site['records'] as Json).entries) {
      final type = EntityType.values.where((t) => t.name == name).firstOrNull;
      // A kind this version of the app does not know yet.
      if (type == null) continue;
      for (final row in (rows as List).cast<Json>()) {
        await _store(type, row);
      }
    }
    await db.into(db.siteCursors).insertOnConflictUpdate(
        SiteCursor(projectId: id, position: site['cursor'] as int));
  }

  /// Erases a site the person no longer belongs to; returns its files.
  Future<List<String>> _forgetSite(String projectId) async {
    final records = await (db.select(db.records)
          ..where((r) => r.projectId.equals(projectId)))
        .get();
    await (db.delete(db.records)..where((r) => r.projectId.equals(projectId)))
        .go();
    await (db.delete(db.siteCursors)
          ..where((c) => c.projectId.equals(projectId)))
        .go();
    return [
      for (final record in records)
        if (_decode(record.data)['fileId'] case final String fileId) fileId,
    ];
  }

  /// Takes in a record as the server holds it.
  Future<void> _store(EntityType type, Json row) async {
    final id = row['id'] as String;
    // Former participants keep signing their past work.
    if (row['deletedAt'] != null && type != EntityType.member) {
      await (db.delete(db.records)
            ..where((r) => r.type.equals(type.name) & r.id.equals(id)))
          .go();
      return;
    }
    final known = await _record(type.name, id);
    if (known?.base case final base?) {
      final before = _decode(base);
      // An answer that was overtaken by a newer one.
      if ((before['rev'] as int) > (row['rev'] as int)) return;
      // Answers to a write lack the joined profile of a participant.
      if (type == EntityType.member) row = {...before, ...row};
    }
    final json = jsonEncode(row);
    await db.into(db.records).insertOnConflictUpdate(LocalRecord(
          type: type.name,
          id: id,
          projectId: (row['projectId'] ?? id) as String,
          base: json,
          data: json,
          state: LocalState.synced,
        ));
    await _recompute(type.name, id, (row['projectId'] ?? id) as String);
  }

  /// Rebuilds what the screens show from the server's state and the changes
  /// still in the queue.
  Future<void> _recompute(String type, String id, String projectId) async {
    final entries = await (db.select(db.outbox)
          ..where((o) =>
              o.type.equals(type) &
              o.entityId.equals(id) &
              o.state.equalsValue(OutboxState.rejected).not())
          ..orderBy([(o) => OrderingTerm.asc(o.position)]))
        .get();
    final known = await _record(type, id);
    final entity = EntityType.values.byName(type);
    var data = known?.base == null ? null : _decode(known!.base!);
    for (final entry in entries) {
      final changes = _decode(entry.data);
      if (entry.kind == OperationKind.create.name) {
        data ??= {
          for (final MapEntry(:key, :value) in entitySpecs[entity]!.entries)
            key: value.defaultValue,
          ...changes,
          'id': id,
          'projectId': projectId,
          'createdBy': userId,
          'createdAt': entry.createdAt,
          'updatedAt': entry.createdAt,
          'rev': 0,
        };
      } else if (data != null) {
        data = {...data, ...completeChanges(entity, data, changes)};
      }
    }
    if (data == null) {
      await (db.delete(db.records)
            ..where((r) => r.type.equals(type) & r.id.equals(id)))
          .go();
      return;
    }
    await db.into(db.records).insertOnConflictUpdate(LocalRecord(
          type: type,
          id: id,
          projectId: projectId,
          base: known?.base,
          data: jsonEncode(data),
          state: entries.any((e) => e.state == OutboxState.conflict)
              ? LocalState.conflict
              : entries.isEmpty
                  ? LocalState.synced
                  : LocalState.waiting,
        ));
  }

  // --- Decisions left to the person --------------------------------------

  /// Sends the change again, now knowing what the other person did.
  Future<void> keepMine(OutboxEntry entry) async {
    await db.transaction(() async {
      final record = await _record(entry.type, entry.entityId);
      final base = record?.base == null ? null : _decode(record!.base!);
      await (db.update(db.outbox)
            ..where((o) => o.position.equals(entry.position)))
          .write(OutboxCompanion(
        operationId: Value(const Uuid().v4()),
        baseRev: Value(base?['rev'] as int? ?? entry.baseRev),
        state: const Value(OutboxState.waiting),
        message: const Value(null),
      ));
      await _recompute(entry.type, entry.entityId, entry.projectId);
    });
    await sync();
  }

  /// Gives up a change that conflicts or was refused.
  Future<void> discard(OutboxEntry entry) async {
    await db.transaction(() async {
      await _remove(entry);
      await _recompute(entry.type, entry.entityId, entry.projectId);
    });
    final fileId = entry.fileId;
    if (fileId != null) await files.forget([fileId]);
  }

  /// Sends a refused operation once more, for example after a role change.
  Future<void> retry(OutboxEntry entry) => keepMine(entry);

  Future<void> markRead([String? noticeId]) async {
    final now = clock().toUtc().toIso8601String();
    await (db.update(db.notices)
          ..where((n) =>
              n.readAt.isNull() &
              (noticeId == null
                  ? const Constant(true)
                  : n.id.equals(noticeId))))
        .write(NoticesCompanion(readAt: Value(now)));
    await api.post(
        '/v1/notifications/read',
        noticeId == null
            ? const {}
            : {
                'ids': [noticeId]
              });
  }

  /// Stops before the database closes.
  Future<void> close() async {
    _closed = true;
    try {
      await _running;
    } on Object {
      // Already reported through [status].
    }
  }

  static Json _decode(String text) => jsonDecode(text) as Json;
}
