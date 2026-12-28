import 'entities.dart';
import 'enums.dart';
import 'permissions.dart';
import 'workflow.dart';

/// What one person may do on one site.
class Access {
  const Access({required this.userId, required this.role});
  final String userId;
  final Role role;

  /// Whether [permission] is granted. Pass [target] when it concerns an
  /// existing record, so that the "own items only" scope can be checked;
  /// without it the answer means "on at least some items".
  bool can(Permission permission, [Json? target]) =>
      switch (scopeOf(role, permission)) {
        Scope.none => false,
        Scope.all => true,
        Scope.own => target == null || isOwn(permission, target),
      };

  /// The meaning of "own" for each permission.
  bool isOwn(Permission permission, Json target) {
    final created = target['createdBy'] == userId;
    final assigned = target['assigneeId'] == userId;
    return switch (permission) {
      // Carrying out work belongs to the person it was given to.
      Permission.taskProgress || Permission.actionPerform => assigned,
      Permission.scheduleManage ||
      Permission.observationEdit =>
        created || assigned,
      _ => created,
    };
  }

  /// Contracts stay between the client and the architect; minutes stay with
  /// their authors until they are published.
  bool canSee(EntityType type, Json row) => switch (type) {
        EntityType.document =>
          row['category'] != DocumentCategory.contrat.name ||
              can(Permission.contractView),
        EntityType.meeting => row['status'] == MeetingStatus.diffuse.name ||
            can(Permission.meetingManage),
        _ => true,
      };
}

/// Says why [access] may not create a [type] record with [data], or null.
String? refuseCreate(Access access, EntityType type, Json data) {
  // Records are born at the start of their workflow, whoever writes them.
  final initial = _initialStatus[type];
  if (initial != null &&
      data.containsKey('status') &&
      data['status'] != initial) {
    return 'Un nouvel élément commence toujours au premier statut.';
  }
  final permission = switch (type) {
    EntityType.task => Permission.taskCreate,
    EntityType.intervention => Permission.scheduleManage,
    EntityType.document => Permission.documentUpload,
    EntityType.documentVersion => Permission.documentRevise,
    EntityType.observation => Permission.observationCreate,
    EntityType.correctiveAction => Permission.actionCreate,
    EntityType.journalEntry => Permission.journalWrite,
    EntityType.photo => Permission.photoAdd,
    EntityType.visit => Permission.visitManage,
    EntityType.meeting => Permission.meetingManage,
    EntityType.comment => Permission.comment,
    // Sites and participants have their own endpoints.
    EntityType.project || EntityType.member => null,
  };
  if (permission == null || !access.can(permission)) return _refused;
  if (type == EntityType.document && !access.canSee(type, data)) {
    return 'Votre rôle ne permet pas de déposer un contrat.';
  }
  if (type == EntityType.documentVersion &&
      (data['visa'] ?? Visa.enAttente.name) != Visa.enAttente.name) {
    return 'Une nouvelle version attend toujours un visa.';
  }
  if (type == EntityType.task &&
      ((data['progress'] ?? 0) != 0 || (data['blockedReason'] ?? '') != '')) {
    return 'Une nouvelle tâche commence sans avancement.';
  }
  return null;
}

const _refused = 'Votre rôle sur ce chantier ne permet pas cette action.';

const _initialStatus = {
  EntityType.task: 'aFaire',
  EntityType.observation: 'ouverte',
  EntityType.correctiveAction: 'aRealiser',
  EntityType.meeting: 'brouillon',
};

/// Says why [access] may not apply [changes] to [row], or null. [row] is the
/// record as it is before the change.
String? refuseUpdate(Access access, EntityType type, Json row, Json changes) {
  bool can(Permission permission) => access.can(permission, row);
  switch (type) {
    case EntityType.project:
      return can(Permission.projectEdit) ? null : _refused;
    case EntityType.member:
      return can(Permission.memberManage) ? null : _refused;
    case EntityType.task:
      const progressFields = {'status', 'progress', 'blockedReason'};
      if (changes.keys.any((key) => !progressFields.contains(key)) &&
          !can(Permission.taskEdit)) {
        return _refused;
      }
      if (changes.keys.any(progressFields.contains)) {
        final from = Task(row).status;
        final to = enumByName(
            TaskStatus.values, changes['status'] ?? row['status'], from);
        if (from != to) return refuseTaskMove(access, row, from, to);
        if (!can(Permission.taskProgress)) return _refused;
        if (changes.containsKey('progress') &&
            from != TaskStatus.enCours &&
            from != TaskStatus.bloquee) {
          return "L'avancement se saisit sur une tâche en cours.";
        }
      }
      return null;
    case EntityType.intervention:
      return can(Permission.scheduleManage) ? null : _refused;
    case EntityType.document:
      return can(Permission.documentRevise) ? null : _refused;
    case EntityType.documentVersion:
      final visaOnly =
          changes.keys.every((key) => key == 'visa' || key == 'visaNote');
      if (visaOnly) return can(Permission.documentVisa) ? null : _refused;
      return 'Une version publiée ne se modifie pas : publiez la suivante.';
    case EntityType.observation:
      final from = Observation(row).status;
      final to = enumByName(
          ObservationStatus.values, changes['status'] ?? row['status'], from);
      final closing = to != from &&
          (to == ObservationStatus.cloturee ||
              from == ObservationStatus.cloturee);
      if (closing && !can(Permission.observationClose)) {
        return 'Votre rôle ne permet pas de clôturer ou de rouvrir une observation.';
      }
      final rest =
          closing ? changes.keys.where((key) => key != 'status') : changes.keys;
      return rest.isEmpty || can(Permission.observationEdit) ? null : _refused;
    case EntityType.correctiveAction:
      final from = CorrectiveAction(row).status;
      final to = enumByName(
          ActionStatus.values, changes['status'] ?? row['status'], from);
      if (from != to) return refuseActionMove(access, row, from, to);
      if (changes.keys.every((key) => key == 'resultNote')) {
        return can(Permission.actionPerform) ? null : _refused;
      }
      return can(Permission.actionValidate) ? null : _refused;
    case EntityType.journalEntry:
      return can(Permission.journalEdit) ? null : _refused;
    case EntityType.photo:
      return can(Permission.photoEdit) ? null : _refused;
    case EntityType.visit:
      return can(Permission.visitManage) ? null : _refused;
    case EntityType.meeting:
      if (Meeting(row).status == MeetingStatus.diffuse) {
        return 'Un compte rendu diffusé ne se modifie plus.';
      }
      return can(Permission.meetingManage) ? null : _refused;
    case EntityType.comment:
      return row['createdBy'] == access.userId ? null : _refused;
  }
}

/// Says why [access] may not remove [row], or null.
String? refuseDelete(Access access, EntityType type, Json row) {
  final permission = switch (type) {
    EntityType.task => Permission.taskEdit,
    EntityType.intervention => Permission.scheduleManage,
    EntityType.document => Permission.documentRevise,
    EntityType.photo => Permission.photoEdit,
    EntityType.visit => Permission.visitManage,
    EntityType.member => Permission.memberManage,
    _ => null,
  };
  if (type == EntityType.comment) {
    return row['createdBy'] == access.userId ? null : _refused;
  }
  if (permission == null) {
    return 'Cet élément fait partie de la mémoire du chantier et ne se supprime pas.';
  }
  return access.can(permission, row) ? null : _refused;
}
