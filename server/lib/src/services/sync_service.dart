import 'dart:convert';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';
import 'errors.dart';
import 'project_service.dart';

/// Reading: what changed on the caller's sites since their last visit.
class SyncService {
  SyncService(this.db, this.store, this.projects);
  final ServerDatabase db;
  final EntityStore store;
  final ProjectService projects;

  /// [cursors] holds, by site, the last position the device received. Sites
  /// missing from the answer are no longer the caller's and must be erased
  /// from the device.
  Future<Json> pull(Caller caller, Json cursors) => db.transaction(() async {
        final memberships = await (db.select(db.members).join([
          innerJoin(
              db.projects, db.projects.id.equalsExp(db.members.projectId)),
        ])
              ..where(db.members.userId.equals(caller.id) &
                  db.members.deletedAt.isNull() &
                  db.projects.deletedAt.isNull()))
            .get();
        final sites = <Json>[];
        for (final row in memberships) {
          final project = row.readTable(db.projects);
          final member = row.readTable(db.members);
          final given = cursors[project.id];
          final since = given is int && given <= project.lastSeq ? given : 0;
          sites.add(await _site(
              Access(
                  userId: caller.id,
                  role: enumByName(Role.values, member.role, Role.entreprise)),
              project,
              // A new role may open or hide records: start again.
              member.seq > since ? 0 : since));
        }
        final notifications = await (db.select(db.notifications)
              ..where((n) => n.userId.equals(caller.id))
              ..orderBy([(n) => OrderingTerm.desc(n.createdAt)])
              ..limit(150))
            .get();
        return {
          'user': publicUser(caller.user),
          'projects': sites,
          'notifications': [
            for (final n in notifications)
              n.toJson()
                ..remove('dedupeKey')
                ..remove('userId'),
          ],
        };
      });

  Future<Json> _site(Access access, ProjectRow project, int since) async {
    final hidden = <String>{};
    final records = <String, List<Json>>{};
    if (!access.can(Permission.contractView)) {
      final contracts = await (db.select(db.documents)
            ..where((d) =>
                d.projectId.equals(project.id) &
                d.category.equals(DocumentCategory.contrat.name)))
          .get();
      hidden.addAll(contracts.map((d) => d.id));
      // What was written about a contract is hidden along with it.
      if (hidden.isNotEmpty) {
        for (final (type, link) in [
          (EntityType.observation, 'documentId'),
          (EntityType.correctiveAction, 'observationId'),
        ]) {
          hidden.addAll([
            for (final row in await store.list(type, project.id))
              if (hidden.contains(row[link])) row['id'] as String,
          ]);
        }
      }
    }
    if (since < project.lastSeq) {
      for (final type in store.types) {
        if (type == EntityType.project) continue;
        final rows = type == EntityType.member
            ? await _members(project.id, since)
            : await store.list(type, project.id, since: since);
        final visible = rows
            .where((row) =>
                access.canSee(type, row) &&
                !hidden.contains(row['id']) &&
                !hidden.contains(row['documentId']) &&
                !hidden.contains(row['parentId']))
            .toList();
        if (visible.isNotEmpty) records[type.name] = visible;
      }
    }
    return {
      'project': project.toJson()..remove('lastSeq'),
      'cursor': project.lastSeq,
      'full': since == 0,
      'records': records,
    };
  }

  Future<List<Json>> _members(String projectId, int since) async {
    final rows = await (db.select(db.members).join([
      innerJoin(db.users, db.users.id.equalsExp(db.members.userId)),
    ])
          ..where(db.members.projectId.equals(projectId) &
              db.members.seq.isBiggerThanValue(since)))
        .get();
    return [
      for (final row in rows)
        {
          ...row.readTable(db.members).toJson(),
          'userName': row.readTable(db.users).name,
          'userCompany': row.readTable(db.users).company,
          'userPhone': row.readTable(db.users).phone,
          'userEmail': row.readTable(db.users).email,
        },
    ];
  }

  Future<void> markRead(Caller caller, List<String>? ids) =>
      (db.update(db.notifications)
            ..where((n) =>
                n.userId.equals(caller.id) &
                n.readAt.isNull() &
                (ids == null ? const Constant(true) : n.id.isIn(ids))))
          .write(NotificationsCompanion(readAt: Value(store.clock().iso)));

  /// The activity of a site, or of one record, newest first.
  Future<List<Json>> history(Caller caller, String projectId,
      {String? entityId, int? before}) async {
    final access = await projects.accessOf(caller.id, projectId);
    if (!access.can(Permission.historyView)) {
      throw const ApiException.forbidden();
    }
    final rows = await (db.select(db.changes).join([
      innerJoin(db.users, db.users.id.equalsExp(db.changes.actorId)),
    ])
          ..where(db.changes.projectId.equals(projectId) &
              (entityId == null
                  ? const Constant(true)
                  : db.changes.entityId.equals(entityId)) &
              (before == null
                  ? const Constant(true)
                  : db.changes.id.isSmallerThanValue(before)))
          ..orderBy([OrderingTerm.desc(db.changes.id)])
          ..limit(60))
        .get();
    final entries = <Json>[];
    for (final row in rows) {
      final change = row.readTable(db.changes);
      if (!await _maySee(access, change)) continue;
      entries.add({
        'id': change.id,
        'entityType': change.entityType,
        'entityId': change.entityId,
        'kind': change.kind,
        'label': change.label,
        'fields': jsonDecode(change.fields),
        'actorName': row.readTable(db.users).name,
        'at': change.at,
      });
    }
    return entries;
  }

  Future<bool> _maySee(Access access, ChangeRow change) async {
    var type = EntityType.values.byName(change.entityType);
    var id = change.entityId;
    // Follow a version, a message or a pinned observation up to its document.
    for (var depth = 0; depth < 5; depth++) {
      final row = await store.find(type, id, includeDeleted: true);
      if (row == null) return true;
      if (type == EntityType.document || type == EntityType.meeting) {
        return access.canSee(type, row);
      }
      if (row['documentId'] is String) {
        type = EntityType.document;
        id = row['documentId'] as String;
      } else if (row['observationId'] is String) {
        type = EntityType.observation;
        id = row['observationId'] as String;
      } else if (row['parentId'] is String) {
        type = EntityType.values.byName(row['parentType'] as String);
        id = row['parentId'] as String;
      } else {
        return true;
      }
    }
    return true;
  }
}
