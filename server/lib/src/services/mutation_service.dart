import 'dart:convert';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';
import 'errors.dart';
import 'notifier.dart';
import 'project_service.dart';

/// The single way to write shared records, online or replayed from a device's
/// queue: idempotence, membership, conflicts, permissions, validation and
/// consequences are settled here, in one transaction per operation.
class MutationService {
  MutationService(this.db, this.store, this.projects, this.notifier);

  final ServerDatabase db;
  final EntityStore store;
  final ProjectService projects;
  final Notifier notifier;

  Future<List<Outcome>> applyAll(Caller caller, List<Operation> batch) async {
    // One after the other: a photo may hang on an observation of this batch.
    final outcomes = <Outcome>[];
    for (final operation in batch) {
      outcomes.add(await apply(caller, operation));
    }
    return outcomes;
  }

  Future<Outcome> apply(Caller caller, Operation operation) async {
    try {
      return await db.transaction(() async {
        final seen = await (db.select(db.appliedOperations)
              ..where((o) => o.id.equals(operation.id)))
            .getSingleOrNull();
        if (seen != null) {
          if (seen.userId != caller.id) throw const ApiException.forbidden();
          return Outcome.fromJson(jsonDecode(seen.outcome) as Json);
        }
        final outcome = await _apply(caller, operation);
        if (outcome.succeeded) {
          await db.into(db.appliedOperations).insert(AppliedOperationRow(
                id: operation.id,
                userId: caller.id,
                outcome: jsonEncode(outcome),
                at: store.clock().iso,
              ));
        }
        return outcome;
      });
    } on ApiException catch (refusal) {
      return Outcome(operation.id, OutcomeStatus.rejected,
          message: refusal.message,
          errors: refusal.fields,
          row: await _visibleRow(caller, operation));
    }
  }

  /// The current record, sent back with a refusal so the device can correct
  /// its copy, but only to somebody entitled to read it.
  Future<Json?> _visibleRow(Caller caller, Operation operation) async {
    try {
      final access = await projects.accessOf(caller.id, operation.projectId);
      final row = await _find(
          operation.type, operation.entityId, access, operation.projectId);
      return row;
    } on ApiException {
      return null;
    }
  }

  Future<Outcome> _apply(Caller caller, Operation operation) async {
    final Operation(:type, :projectId, :entityId, :data) = operation;
    if (!isUuid(entityId) || !isUuid(operation.id)) {
      throw const ApiException.invalid('Opération non reconnue.');
    }
    final access = await projects.accessOf(caller.id, projectId);
    if (operation.kind == OperationKind.create) {
      return Outcome(operation.id, OutcomeStatus.applied,
          row: await _create(caller, access, operation));
    }

    final row = await _find(type, entityId, access, projectId);
    if (row == null) {
      throw const ApiException.notFound(
          "Cet élément n'existe plus sur le chantier.");
    }
    if (operation.kind == OperationKind.delete) {
      final refusal = refuseDelete(access, type, row);
      if (refusal != null) throw ApiException.forbidden(refusal);
      if (type == EntityType.member) await _keepOneManager(row, {});
      final removed = await store.remove(type, row, caller.id, caller.deviceId);
      return Outcome(operation.id, OutcomeStatus.applied, row: removed);
    }

    final errors = validateFields(type, data, creating: false);
    if (errors.isNotEmpty || data.isEmpty) {
      throw ApiException.invalid(
          errors.values.firstOrNull ?? 'Aucune modification.',
          fields: errors);
    }
    var merged = false;
    if (operation.baseRev < (row['rev'] as int)) {
      final changed = await store.fieldsChangedSince(
          entityId, operation.baseRev, caller.deviceId);
      final clash = [
        for (final MapEntry(:key, :value) in data.entries)
          if (changed.contains(key) && row[key] != value) key,
      ];
      if (clash.isNotEmpty) {
        return Outcome(operation.id, OutcomeStatus.conflict,
            row: row,
            conflictingFields: clash,
            message: 'Modifié entre-temps par une autre personne.');
      }
      merged = changed.isNotEmpty;
    }
    final updated = await _update(caller, access, type, row, data);
    return Outcome(
        operation.id, merged ? OutcomeStatus.merged : OutcomeStatus.applied,
        row: updated);
  }

  Future<Json?> _find(
      EntityType type, String id, Access access, String projectId) async {
    final row = await store.find(type, id);
    if (row == null || (row['projectId'] ?? row['id']) != projectId) {
      return null;
    }
    if (!access.canSee(type, row)) return null;
    final document = switch (type) {
      EntityType.document => row,
      EntityType.documentVersion => await store.find(
          EntityType.document, row['documentId'] as String,
          includeDeleted: true),
      _ => null,
    };
    return document == null || access.canSee(EntityType.document, document)
        ? row
        : null;
  }

  Future<Json> _create(
      Caller caller, Access access, Operation operation) async {
    final Operation(:type, :projectId, :entityId, :data) = operation;
    final refusal = refuseCreate(access, type, data);
    if (refusal != null) throw ApiException.forbidden(refusal);
    final complete = {
      for (final MapEntry(:key, :value) in entitySpecs[type]!.entries)
        if (value.defaultValue != null) key: value.defaultValue,
      ...data,
    };
    final errors = validateFields(type, data, creating: true)
      ..addAll(validateRecord(type, complete));
    if (errors.isNotEmpty) {
      throw ApiException.invalid(errors.values.first, fields: errors);
    }
    if (await store.find(type, entityId, includeDeleted: true) != null) {
      throw const ApiException.invalid('Cet élément existe déjà.');
    }
    await _checkReferences(caller, access, type, projectId, data);
    // An engineer or a contractor plans only their own presence.
    if (type == EntityType.intervention &&
        scopeOf(access.role, Permission.scheduleManage) == Scope.own &&
        data['assigneeId'] != caller.id) {
      throw const ApiException.forbidden(
          'Vous pouvez planifier uniquement vos propres interventions.');
    }
    var extra = const <String, dynamic>{};
    Json? document;
    if (type == EntityType.documentVersion) {
      document = await _find(
          EntityType.document, data['documentId'] as String, access, projectId);
      if (document == null) {
        throw const ApiException.notFound('Document introuvable.');
      }
      if (!access.can(Permission.documentRevise, document)) {
        throw const ApiException.forbidden();
      }
      extra = {'number': (document['versionNumber'] as int) + 1};
    }
    if (type == EntityType.document) extra = {'versionNumber': 1};

    final row = await store.insert(type, entityId, projectId,
        {...data, ...extra}, caller.id, caller.deviceId);

    if (type == EntityType.document) {
      await store.insert(
          EntityType.documentVersion,
          const Uuid().v4(),
          projectId,
          {'documentId': entityId, 'fileId': data['fileId'], 'number': 1},
          caller.id,
          caller.deviceId);
    }
    if (document != null) {
      await _change(caller, EntityType.document, document,
          {'fileId': data['fileId'], 'versionNumber': extra['number']});
    }
    if (type == EntityType.correctiveAction) {
      final observation = (await store.find(
          EntityType.observation, data['observationId'] as String))!;
      if (observation['status'] != ObservationStatus.enTraitement.name) {
        await _change(caller, EntityType.observation, observation,
            {'status': ObservationStatus.enTraitement.name});
      }
    }
    await notifier.created(caller, type, row);
    return row;
  }

  Future<Json> _update(Caller caller, Access access, EntityType type, Json row,
      Json data) async {
    final changes = {
      for (final MapEntry(:key, :value) in data.entries)
        if (row[key] != value) key: value,
    };
    if (changes.isEmpty) return row;
    final refusal = refuseUpdate(access, type, row, changes);
    if (refusal != null) throw ApiException.forbidden(refusal);
    final complete = completeChanges(type, row, changes);
    final errors = validateRecord(type, {...row, ...complete});
    if (errors.isNotEmpty) {
      throw ApiException.invalid(errors.values.first, fields: errors);
    }
    final projectId = (row['projectId'] ?? row['id']) as String;
    await _checkReferences(caller, access, type, projectId, changes);
    if (type == EntityType.intervention &&
        scopeOf(access.role, Permission.scheduleManage) == Scope.own &&
        (changes['assigneeId'] ?? caller.id) != caller.id) {
      throw const ApiException.forbidden(
          'Vous pouvez planifier uniquement vos propres interventions.');
    }
    if (type == EntityType.member) await _keepOneManager(row, changes);
    if (type == EntityType.observation &&
        changes['status'] == ObservationStatus.cloturee.name) {
      await _checkClosure(row);
    }
    if (type == EntityType.documentVersion) complete['visaBy'] = caller.id;
    final updated = await _change(caller, type, row, complete);
    if (type == EntityType.correctiveAction && changes.containsKey('status')) {
      await _followActions(caller, updated);
    }
    return updated;
  }

  Future<Json> _change(
      Caller caller, EntityType type, Json row, Json changes) async {
    final updated =
        await store.update(type, row, changes, caller.id, caller.deviceId);
    await notifier.updated(caller, type, row, updated);
    return updated;
  }

  /// A site always keeps somebody who can manage its participants.
  Future<void> _keepOneManager(Json member, Json changes) async {
    if (member['role'] != Role.maitreOuvrage.name) return;
    final to = changes['role'] ?? (changes.isEmpty ? null : member['role']);
    if (to == Role.maitreOuvrage.name) return;
    final members =
        await store.list(EntityType.member, member['projectId'] as String);
    if (!members.any((m) =>
        m['id'] != member['id'] && m['role'] == Role.maitreOuvrage.name)) {
      throw const ApiException.invalid(
          "Le chantier doit garder au moins un maître d'ouvrage.");
    }
  }

  Future<void> _checkClosure(Json observation) async {
    final actions = await store.children(EntityType.correctiveAction,
        'observation_id', observation['id'] as String);
    final open =
        actions.where((a) => a['status'] != ActionStatus.validee.name).length;
    if (open > 0) {
      throw ApiException.invalid(open == 1
          ? "Une action corrective n'est pas encore validée."
          : '$open actions correctives ne sont pas encore validées.');
    }
  }

  /// Moves an observation along with its corrective actions; closing it stays
  /// a decision somebody takes.
  Future<void> _followActions(Caller caller, Json action) async {
    final observation = await store.find(
        EntityType.observation, action['observationId'] as String);
    if (observation == null) return;
    final actions = await store.children(EntityType.correctiveAction,
        'observation_id', observation['id'] as String);
    final done = actions.every((a) =>
        a['status'] == ActionStatus.realisee.name ||
        a['status'] == ActionStatus.validee.name);
    final status =
        done ? ObservationStatus.aVerifier : ObservationStatus.enTraitement;
    if (observation['status'] != status.name) {
      await _change(
          caller, EntityType.observation, observation, {'status': status.name});
    }
  }

  /// Everything a record points at must exist on the same site and be
  /// visible to the author.
  Future<void> _checkReferences(Caller caller, Access access, EntityType type,
      String projectId, Json data) async {
    Never fail(String field, String message) =>
        throw ApiException.invalid(message, fields: {field: message});

    final assignee = data['assigneeId'];
    if (assignee is String) {
      final member = await (db.select(db.members)
            ..where((m) =>
                m.projectId.equals(projectId) &
                m.userId.equals(assignee) &
                m.deletedAt.isNull()))
          .getSingleOrNull();
      if (member == null) {
        fail('assigneeId', 'Cette personne ne participe pas au chantier.');
      }
    }
    final fileId = data['fileId'];
    if (fileId is String) {
      final file = await (db.select(db.storedFiles)
            ..where((f) =>
                f.id.equals(fileId) &
                f.projectId.equals(projectId) &
                f.uploadedBy.equals(caller.id)))
          .getSingleOrNull();
      if (file == null) fail('fileId', "Le fichier n'a pas été reçu.");
      if (type == EntityType.photo && !file.mime.startsWith('image/')) {
        fail('fileId', 'Une photo doit être une image.');
      }
      if (type == EntityType.photo && file.mime.startsWith('image/vnd')) {
        fail('fileId', 'Une photo doit être une image.');
      }
    }
    final documentId = data['documentId'];
    if (documentId is String &&
        await _find(EntityType.document, documentId, access, projectId) ==
            null) {
      fail('documentId', 'Document introuvable.');
    }
    final observationId = data['observationId'];
    if (observationId is String &&
        await _find(EntityType.observation, observationId, access, projectId) ==
            null) {
      fail('observationId', 'Observation introuvable.');
    }
    final parentId = data['parentId'];
    if (parentId is String) {
      final parentType = EntityType.values
          .where((t) => t.name == data['parentType'])
          .firstOrNull;
      final allowed = type == EntityType.photo ? photographable : discussable;
      if (parentType == null ||
          !allowed.contains(parentType) ||
          await _find(parentType, parentId, access, projectId) == null) {
        fail('parentId', "L'élément rattaché est introuvable.");
      }
    }
  }
}
