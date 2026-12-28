import 'dart:convert';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';

import '../db/database.dart';
import 'auth_service.dart';

/// Reads and writes every kind of shared record in the same way: each write
/// moves the record's revision, takes the next number in the site's stream
/// and leaves a line in the history.
class EntityStore {
  EntityStore(this.db, this.clock) {
    _add(EntityType.project, db.projects, ProjectRow.fromJson);
    _add(EntityType.member, db.members, MemberRow.fromJson);
    _add(EntityType.task, db.tasks, TaskRow.fromJson);
    _add(EntityType.intervention, db.interventions, InterventionRow.fromJson);
    _add(EntityType.document, db.documents, DocumentRow.fromJson);
    _add(EntityType.documentVersion, db.documentVersions,
        DocumentVersionRow.fromJson);
    _add(EntityType.observation, db.observations, ObservationRow.fromJson);
    _add(EntityType.correctiveAction, db.correctiveActions,
        CorrectiveActionRow.fromJson);
    _add(EntityType.journalEntry, db.journalEntries, JournalEntryRow.fromJson);
    _add(EntityType.visit, db.visits, VisitRow.fromJson);
    _add(EntityType.meeting, db.meetings, MeetingRow.fromJson);
    _add(EntityType.photo, db.photos, PhotoRow.fromJson);
    _add(EntityType.comment, db.comments, CommentRow.fromJson);
  }

  final ServerDatabase db;
  final Clock clock;
  final _tables = <EntityType, _Binding>{};

  void _add<T extends Table, D extends DataClass>(
      EntityType type, TableInfo<T, D> table, D Function(Json json) fromJson) {
    _tables[type] = _Binding(table, (json) => fromJson(json) as Insertable);
  }

  /// Kinds that travel in a site's synchronisation, parents first.
  Iterable<EntityType> get types => _tables.keys;

  Future<Json?> find(EntityType type, String id,
      {bool includeDeleted = false}) async {
    final rows = await _select(type, 'id = ?', [Variable(id)]);
    if (rows.isEmpty) return null;
    return !includeDeleted && rows.first['deletedAt'] != null
        ? null
        : rows.first;
  }

  /// Live records of a site, or, given [since], everything that changed after
  /// that point, removed records included.
  Future<List<Json>> list(EntityType type, String projectId, {int? since}) =>
      _select(
        type,
        'project_id = ? AND ${since == null ? 'deleted_at IS NULL' : 'seq > ?'} ORDER BY seq',
        [Variable(projectId), if (since != null) Variable(since)],
      );

  Future<List<Json>> children(
          EntityType type, String column, String parentId) =>
      _select(type, '$column = ? AND deleted_at IS NULL ORDER BY seq',
          [Variable(parentId)]);

  /// [where] is always a literal of this file, never request data.
  Future<List<Json>> _select(
      EntityType type, String where, List<Variable> variables) async {
    final table = _tables[type]!.table;
    final rows = await db.customSelect(
      'SELECT * FROM ${table.actualTableName} WHERE $where',
      variables: variables,
      readsFrom: {table},
    ).get();
    return [
      for (final row in rows) (await table.map(row.data) as DataClass).toJson(),
    ];
  }

  Future<Json> insert(EntityType type, String id, String projectId, Json fields,
      String actorId, String deviceId) async {
    final now = clock().iso;
    final json = {
      for (final MapEntry(:key, :value) in entitySpecs[type]!.entries)
        key: value.defaultValue,
      ...fields,
      'id': id,
      'projectId': projectId,
      'createdBy': actorId,
      'createdAt': now,
      'updatedAt': now,
      'rev': 1,
      'seq': type == EntityType.project ? 1 : await _nextSeq(projectId),
      'deletedAt': null,
      if (type == EntityType.project) 'lastSeq': 1,
    };
    final binding = _tables[type]!;
    await db.into(binding.table).insert(binding.toRow(json));
    await _record(type, json, 'create', {}, actorId, deviceId);
    return json;
  }

  /// Applies [changes] to [row] and returns the new record. Changes that
  /// change nothing are dropped.
  Future<Json> update(
      EntityType type, Json row, Json changes, String actorId, String deviceId,
      {String kind = 'update'}) async {
    final fields = {
      for (final MapEntry(:key, :value) in changes.entries)
        if (row[key] != value) key: value,
    };
    if (fields.isEmpty) return row;
    final projectId = (row['projectId'] ?? row['id']) as String;
    final seq = await _nextSeq(projectId);
    final json = {
      ...row,
      ...fields,
      'updatedAt': clock().iso,
      'rev': (row['rev'] as int) + 1,
      'seq': seq,
      if (type == EntityType.project) 'lastSeq': seq,
    };
    final binding = _tables[type]!;
    await db.update(binding.table).replace(binding.toRow(json));
    await _record(
        type,
        json,
        kind,
        {
          for (final MapEntry(:key, :value) in fields.entries)
            key: [row[key], value],
        },
        actorId,
        deviceId);
    return json;
  }

  Future<Json> remove(
          EntityType type, Json row, String actorId, String deviceId) =>
      update(type, row, {'deletedAt': clock().iso}, actorId, deviceId,
          kind: 'delete');

  Future<int> _nextSeq(String projectId) async {
    final rows = await db.customWriteReturning(
      'UPDATE projects SET last_seq = last_seq + 1 WHERE id = ? RETURNING last_seq',
      variables: [Variable(projectId)],
      updates: {db.projects},
    );
    return rows.single.read<int>('last_seq');
  }

  Future<void> _record(EntityType type, Json json, String kind, Json fields,
      String actorId, String deviceId) async {
    await db.into(db.changes).insert(ChangesCompanion.insert(
          projectId: (json['projectId'] ?? json['id']) as String,
          entityType: type.name,
          entityId: json['id'] as String,
          rev: json['rev'] as int,
          kind: kind,
          label: _label(type, json),
          actorId: actorId,
          deviceId: deviceId,
          fields: jsonEncode(fields),
          at: json['updatedAt'] as String,
        ));
  }

  static String _label(EntityType type, Json json) {
    final text = (json['title'] ??
        json['name'] ??
        json['subject'] ??
        json['purpose'] ??
        json['description'] ??
        json['caption'] ??
        json['body'] ??
        json['workDone'] ??
        json['date'] ??
        '') as String;
    return text.length > 120 ? '${text.substring(0, 119)}…' : text;
  }

  /// Fields of a record that people on other devices changed after [rev].
  Future<Set<String>> fieldsChangedSince(
      String entityId, int rev, String deviceId) async {
    final rows = await (db.select(db.changes)
          ..where((c) =>
              c.entityId.equals(entityId) &
              c.rev.isBiggerThanValue(rev) &
              c.deviceId.equals(deviceId).not()))
        .get();
    return {
      for (final row in rows) ...(jsonDecode(row.fields) as Map).keys.cast(),
    };
  }
}

class _Binding {
  _Binding(this.table, this.toRow);
  final TableInfo table;
  final Insertable Function(Json json) toRow;
}
