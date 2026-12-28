import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';

/// Decides who hears about what. Nobody is notified of their own actions.
class Notifier {
  Notifier(this.db, this.store, this.clock);
  final ServerDatabase db;
  final EntityStore store;
  final Clock clock;

  Future<void> _send(Iterable<String?> users, String projectId, EntityType type,
      String entityId, String title, String body,
      {String? except, String? dedupeKey}) async {
    final active = {
      for (final m in await _members(projectId)) m.userId: m,
    };
    for (final user in users.nonNulls.toSet()) {
      if (user == except || !active.containsKey(user)) continue;
      await db.into(db.notifications).insert(
            NotificationsCompanion.insert(
              id: const Uuid().v4(),
              userId: user,
              projectId: projectId,
              entityType: type.name,
              entityId: entityId,
              title: title,
              body: body.length > 240 ? '${body.substring(0, 239)}…' : body,
              createdAt: clock().iso,
              dedupeKey: Value(dedupeKey == null ? null : '$dedupeKey:$user'),
            ),
            onConflict: DoNothing(target: [db.notifications.dedupeKey]),
          );
    }
  }

  Future<List<MemberRow>> _members(String projectId) => (db.select(db.members)
        ..where((m) => m.projectId.equals(projectId) & m.deletedAt.isNull()))
      .get();

  Future<Iterable<String>> _withPermission(
          String projectId, Permission permission) async =>
      (await _members(projectId))
          .where((m) =>
              scopeOf(enumByName(Role.values, m.role, Role.entreprise),
                  permission) ==
              Scope.all)
          .map((m) => m.userId);

  Future<void> memberJoined(Caller who, Json project, String role) async {
    final id = project['id'] as String;
    await _send(
        await _withPermission(id, Permission.memberInvite),
        id,
        EntityType.member,
        who.id,
        '${who.user.name} rejoint le chantier',
        '${enumByName(Role.values, role, Role.entreprise).label} · ${project['name']}',
        except: who.id);
  }

  Future<void> created(Caller actor, EntityType type, Json row) async {
    final project = row['projectId'] as String;
    final id = row['id'] as String;
    final by = actor.user.name;
    Future<void> tell(Iterable<String?> users, String title, String body) =>
        _send(users, project, type, id, title, body, except: actor.id);

    switch (type) {
      case EntityType.task:
        await tell([Task(row).assigneeId], 'Nouvelle tâche pour vous',
            Task(row).title);
      case EntityType.intervention:
        await tell([Intervention(row).assigneeId], 'Intervention planifiée',
            '${Intervention(row).title} · ${_period(row)}');
      case EntityType.document:
        final members = await _members(project);
        await tell(
            members
                .where((m) => Access(
                        userId: m.userId,
                        role: enumByName(Role.values, m.role, Role.entreprise))
                    .canSee(type, row))
                .map((m) => m.userId),
            'Nouveau document',
            '${SiteDocument(row).title} · $by');
      case EntityType.observation:
        final observation = Observation(row);
        await tell([
          observation.assigneeId,
          ...await _withPermission(project, Permission.observationClose),
        ], 'Observation ${observation.severity.label.toLowerCase()}',
            observation.title);
      case EntityType.correctiveAction:
        // Actions are read on the page of their observation.
        final action = CorrectiveAction(row);
        await _send([action.assigneeId], project, EntityType.observation,
            action.observationId, 'Action corrective à réaliser',
            action.description,
            except: actor.id);
      case EntityType.visit:
        await tell(
            (await _members(project)).map((m) => m.userId),
            'Visite de chantier',
            '${Visit(row).purpose} · ${_date(row['date'])}');
      case EntityType.comment:
        await _comment(actor, row);
      default:
        break;
    }
  }

  Future<void> _comment(Caller actor, Json row) async {
    final comment = Comment(row);
    final type = EntityType.values.byName(comment.parentType);
    final parent = await store.find(type, comment.parentId);
    final others =
        await store.children(EntityType.comment, 'parent_id', comment.parentId);
    await _send([
      if (type == EntityType.project)
        ...(await _members(comment.projectId)).map((m) => m.userId),
      parent?['createdBy'] as String?,
      parent?['assigneeId'] as String?,
      for (final other in others) other['createdBy'] as String?,
    ], comment.projectId, type, comment.parentId, '${actor.user.name} a écrit',
        comment.body,
        except: actor.id);
  }

  Future<void> updated(
      Caller actor, EntityType type, Json before, Json after) async {
    final project = (after['projectId'] ?? after['id']) as String;
    final id = after['id'] as String;
    Future<void> tell(Iterable<String?> users, String title, String body) =>
        _send(users, project, type, id, title, body, except: actor.id);
    bool moved(String field) => before[field] != after[field];
    final author = after['createdBy'] as String?;
    final assignee = after['assigneeId'] as String?;

    switch (type) {
      case EntityType.task:
        final task = Task(after);
        if (moved('assigneeId')) {
          await tell([assignee], 'Tâche confiée', task.title);
        }
        if (moved('status')) {
          switch (task.status) {
            case TaskStatus.aValider:
              await tell([
                author,
                ...await _withPermission(project, Permission.taskValidate),
              ], 'Tâche à valider', task.title);
            case TaskStatus.terminee:
              await tell([assignee, author], 'Tâche validée', task.title);
            case TaskStatus.bloquee:
              await tell([
                author,
                ...await _withPermission(project, Permission.taskEdit),
              ], 'Tâche bloquée', '${task.title} · ${task.blockedReason}');
            case TaskStatus.enCours
                when before['status'] == TaskStatus.aValider.name:
              await tell([assignee], 'Tâche à reprendre', task.title);
            default:
              break;
          }
        } else if (moved('dueDate')) {
          await tell([assignee], 'Échéance modifiée',
              '${task.title} · ${_date(after['dueDate'])}');
        }
      case EntityType.intervention:
        if (moved('startDate') ||
            moved('endDate') ||
            moved('assigneeId') ||
            moved('status')) {
          await tell([assignee, author], 'Intervention modifiée',
              '${Intervention(after).title} · ${_period(after)} · ${Intervention(after).status.label}');
        }
      case EntityType.document:
        if (moved('versionNumber')) {
          final members = await _members(project);
          await tell(
              members
                  .where((m) => Access(
                          userId: m.userId,
                          role:
                              enumByName(Role.values, m.role, Role.entreprise))
                      .canSee(type, after))
                  .map((m) => m.userId),
              'Version ${after['versionNumber']} publiée',
              SiteDocument(after).title);
        }
      case EntityType.documentVersion:
        if (moved('visa')) {
          final version = DocumentVersion(after);
          final document =
              await store.find(EntityType.document, version.documentId);
          await _send(
              [author, document?['createdBy'] as String?],
              project,
              EntityType.document,
              version.documentId,
              'Visa : ${version.visa.label.toLowerCase()}',
              '${document?['title']} · version ${version.number}',
              except: actor.id);
        }
      case EntityType.observation:
        if (moved('assigneeId')) {
          await tell(
              [assignee], 'Observation à traiter', Observation(after).title);
        }
        if (moved('status')) {
          await tell([
            author,
            assignee,
            if (after['status'] == ObservationStatus.aVerifier.name)
              ...await _withPermission(project, Permission.observationClose),
          ], 'Observation : ${Observation(after).status.label.toLowerCase()}',
              Observation(after).title);
        }
      case EntityType.correctiveAction:
        if (moved('status')) {
          final action = CorrectiveAction(after);
          await _send([
            assignee,
            author,
            if (action.status == ActionStatus.realisee)
              ...await _withPermission(project, Permission.actionValidate),
          ], project, EntityType.observation, action.observationId,
              'Action ${action.status.label.toLowerCase()}', action.description,
              except: actor.id);
        }
      case EntityType.meeting:
        if (moved('status')) {
          await tell((await _members(project)).map((m) => m.userId),
              'Compte rendu diffusé', Meeting(after).subject);
        }
      default:
        break;
    }
  }

  /// Reminds assignees once of work due tomorrow and once of late work.
  Future<void> sendReminders() async {
    final now = clock();
    final today = dayString(now);
    final tomorrow = dayString(DateTime(now.year, now.month, now.day + 1));
    final due = await (db.select(db.tasks)
          ..where((t) =>
              t.deletedAt.isNull() &
              t.assigneeId.isNotNull() &
              t.status.isNotIn(
                  [TaskStatus.terminee.name, TaskStatus.aValider.name]) &
              t.dueDate.isSmallerOrEqualValue(tomorrow)))
        .get();
    for (final task in due) {
      final late = task.dueDate!.compareTo(today) < 0;
      await _send(
          [task.assigneeId],
          task.projectId,
          EntityType.task,
          task.id,
          late
              ? 'Tâche en retard'
              : task.dueDate == today
                  ? "Échéance aujourd'hui"
                  : 'Échéance demain',
          task.title,
          dedupeKey: '${late ? 'late' : 'due'}:${task.id}:${task.dueDate}');
    }
  }

  static String _date(Object? day) {
    if (day is! String) return 'sans date';
    final [year, month, date] = day.split('-');
    return '$date/$month/$year';
  }

  static String _period(Json row) => row['startDate'] == row['endDate']
      ? _date(row['startDate'])
      : 'du ${_date(row['startDate'])} au ${_date(row['endDate'])}';
}
