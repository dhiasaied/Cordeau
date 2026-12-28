import 'package:cordeau_core/cordeau_core.dart';
import 'package:test/test.dart';

Access as(Role role, [String user = 'me']) => Access(userId: user, role: role);

void main() {
  group('permission matrix', () {
    test('covers every permission for every role', () {
      for (final permission in Permission.values) {
        expect(permissionMatrix[permission], hasLength(Role.values.length),
            reason: permission.name);
      }
    });

    test('only the client manages participants', () {
      for (final role in Role.values) {
        expect(
            as(role).can(Permission.memberManage), role == Role.maitreOuvrage);
      }
    });

    test('nobody can invite above their own reach', () {
      expect(
          invitableRoles(Role.architecte), isNot(contains(Role.maitreOuvrage)));
      expect(invitableRoles(Role.entreprise), isEmpty);
      for (final role in Role.values) {
        expect(invitableRoles(role).isNotEmpty,
            as(role).can(Permission.memberInvite));
      }
    });

    test('own scope follows the assignee for work, the author otherwise', () {
      final contractor = as(Role.entreprise);
      expect(contractor.can(Permission.taskProgress, {'assigneeId': 'me'}),
          isTrue);
      expect(contractor.can(Permission.taskProgress, {'createdBy': 'me'}),
          isFalse);
      expect(contractor.can(Permission.photoEdit, {'createdBy': 'me'}), isTrue);
      expect(contractor.can(Permission.photoEdit, {'createdBy': 'x'}), isFalse);
    });

    test('contracts are hidden from engineers and contractors', () {
      final contract = {'category': 'contrat'};
      expect(
          as(Role.maitreOuvrage).canSee(EntityType.document, contract), isTrue);
      expect(
          as(Role.entreprise).canSee(EntityType.document, contract), isFalse);
      expect(refuseCreate(as(Role.entreprise), EntityType.document, contract),
          isNotNull);
    });
  });

  group('task workflow', () {
    Json task(TaskStatus status) =>
        {'status': status.name, 'assigneeId': 'me', 'createdBy': 'other'};

    test('a contractor carries the work up to validation, no further', () {
      final contractor = as(Role.entreprise);
      expect(nextTaskStatuses(contractor, task(TaskStatus.enCours)),
          contains(TaskStatus.aValider));
      expect(nextTaskStatuses(contractor, task(TaskStatus.aValider)), isEmpty);
      expect(
          refuseUpdate(contractor, EntityType.task, task(TaskStatus.aValider),
              {'status': 'terminee'}),
          isNotNull);
    });

    test('no one skips validation', () {
      for (final role in Role.values) {
        expect(
            refuseUpdate(as(role), EntityType.task, task(TaskStatus.enCours),
                {'status': 'terminee'}),
            isNotNull);
      }
    });

    test('a contractor cannot slip an edit in with a status', () {
      expect(
          refuseUpdate(
              as(Role.entreprise),
              EntityType.task,
              task(TaskStatus.enCours),
              {'status': 'aValider', 'dueDate': '2030-01-01'}),
          isNotNull);
    });

    test('validation completes the progress', () {
      expect(
          completeChanges(
              EntityType.task, {'progress': 60}, {'status': 'terminee'}),
          {'status': 'terminee', 'progress': 100});
    });

    test('a blocked task needs a reason, and drops it when it resumes', () {
      expect(validateRecord(EntityType.task, {'status': 'bloquee'}),
          contains('blockedReason'));
      expect(
          completeChanges(EntityType.task, {'blockedReason': 'Pluie'},
              {'status': 'enCours'})['blockedReason'],
          '');
    });
  });

  group('validation', () {
    test('refuses unknown, missing, oversized and malformed values', () {
      expect(validateFields(EntityType.task, {}, creating: true),
          contains('title'));
      expect(
          validateFields(EntityType.task, {'title': 'a', 'rev': 3},
              creating: true),
          contains('rev'));
      expect(
          validateFields(EntityType.task, {'title': 'a' * 161}, creating: true),
          contains('title'));
      expect(
          validateFields(EntityType.task, {'dueDate': '2026-02-31'},
              creating: false),
          contains('dueDate'));
      expect(
          validateFields(EntityType.task, {'priority': 'urgent'},
              creating: false),
          contains('priority'));
      expect(
          validateFields(EntityType.document, {'category': 'plan'},
              creating: false),
          contains('category'));
    });

    test('an intervention ends after it starts', () {
      expect(
          validateRecord(EntityType.intervention,
              {'startDate': '2026-05-04', 'endDate': '2026-05-03'}),
          contains('endDate'));
    });
  });

  test('progress counts unvalidated work below 100 %', () {
    final tasks = [
      const Task({'status': 'terminee', 'lot': 'Gros œuvre'}),
      const Task({'status': 'aValider', 'progress': 100, 'lot': ''}),
    ];
    expect(overallProgress(tasks), closeTo(.975, .0001));
    expect(progressByLot(tasks).keys, ['Gros œuvre', '']);
    expect(overallProgress(const []), 0);
  });

  test('only field entry works offline', () {
    expect(
        worksOffline(
            EntityType.task, OperationKind.update, {'status': 'enCours'}),
        isTrue);
    expect(worksOffline(EntityType.task, OperationKind.update, {'title': 'x'}),
        isFalse);
    expect(worksOffline(EntityType.meeting, OperationKind.create, {}), isFalse);
  });
}
