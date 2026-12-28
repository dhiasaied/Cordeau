import 'access.dart';
import 'entities.dart';
import 'enums.dart';
import 'permissions.dart';

/// Allowed moves of a task and the permission each one needs.
///
/// The person doing the work takes a task as far as "à valider"; accepting it,
/// sending it back or reopening it belongs to those who may validate.
const Map<TaskStatus, Map<TaskStatus, Permission>> taskMoves = {
  TaskStatus.aFaire: {
    TaskStatus.enCours: Permission.taskProgress,
    TaskStatus.bloquee: Permission.taskProgress,
  },
  TaskStatus.enCours: {
    TaskStatus.aValider: Permission.taskProgress,
    TaskStatus.bloquee: Permission.taskProgress,
    TaskStatus.aFaire: Permission.taskProgress,
  },
  TaskStatus.bloquee: {
    TaskStatus.enCours: Permission.taskProgress,
    TaskStatus.aFaire: Permission.taskProgress,
  },
  TaskStatus.aValider: {
    TaskStatus.terminee: Permission.taskValidate,
    TaskStatus.enCours: Permission.taskValidate,
  },
  TaskStatus.terminee: {TaskStatus.enCours: Permission.taskValidate},
};

String? refuseTaskMove(
    Access access, Json task, TaskStatus from, TaskStatus to) {
  final permission = taskMoves[from]?[to];
  if (permission == null) {
    return 'Une tâche « ${from.label} » ne passe pas directement à « ${to.label} ».';
  }
  if (!access.can(permission, task)) {
    return permission == Permission.taskValidate
        ? 'Seule une personne habilitée peut valider ou rouvrir cette tâche.'
        : 'Seule la personne en charge de la tâche peut changer son statut.';
  }
  return null;
}

/// The next statuses [access] may give to [task].
List<TaskStatus> nextTaskStatuses(Access access, Json task) {
  final from = Task(task).status;
  return [
    for (final MapEntry(key: to, value: permission)
        in (taskMoves[from] ?? const {}).entries)
      if (access.can(permission, task)) to,
  ];
}

const Map<ActionStatus, Map<ActionStatus, Permission>> actionMoves = {
  ActionStatus.aRealiser: {ActionStatus.realisee: Permission.actionPerform},
  ActionStatus.refusee: {ActionStatus.realisee: Permission.actionPerform},
  ActionStatus.realisee: {
    ActionStatus.validee: Permission.actionValidate,
    ActionStatus.refusee: Permission.actionValidate,
  },
  ActionStatus.validee: {ActionStatus.refusee: Permission.actionValidate},
};

String? refuseActionMove(
    Access access, Json action, ActionStatus from, ActionStatus to) {
  final permission = actionMoves[from]?[to];
  if (permission == null) {
    return 'Une action « ${from.label} » ne passe pas directement à « ${to.label} ».';
  }
  return access.can(permission, action)
      ? null
      : permission == Permission.actionValidate
          ? 'Seule une personne habilitée peut valider cette action.'
          : "Seule la personne en charge de l'action peut la déclarer réalisée.";
}

/// Adds to [changes] what follows from them. The app applies the same
/// function offline, so both sides show the same result.
Json completeChanges(EntityType type, Json row, Json changes) {
  if (type != EntityType.task || !changes.containsKey('status')) return changes;
  return {
    ...changes,
    // Asking for a check means the work is done, as far as its author knows.
    if (changes['status'] == TaskStatus.aValider.name ||
        changes['status'] == TaskStatus.terminee.name)
      'progress': 100,
    if (changes['status'] == TaskStatus.aFaire.name) 'progress': 0,
    if (changes['status'] != TaskStatus.bloquee.name &&
        (row['blockedReason'] as String? ?? '').isNotEmpty)
      'blockedReason': '',
  };
}
