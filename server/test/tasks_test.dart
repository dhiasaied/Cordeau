import 'package:cordeau_core/cordeau_core.dart';
import 'package:test/test.dart';

import 'harness.dart';

void main() {
  late TestServer server;
  late Crew crew;
  setUp(() async {
    server = await TestServer.start();
    crew = await server.crew();
  });

  test('a task goes from the contractor to validation and back', () async {
    var task = await crew.task(crew.architect);
    Future<Outcome> move(Person who, TaskStatus to,
        [Json more = const {}]) async {
      final outcome =
          await who.update(EntityType.task, task, {'status': to.name, ...more});
      if (outcome.succeeded) task = outcome.row!;
      return outcome;
    }

    expect(await crew.contractor.notifications(),
        contains('Nouvelle tâche pour vous'));
    expect((await move(crew.engineer, TaskStatus.enCours)).succeeded, isFalse);
    expect((await move(crew.contractor, TaskStatus.enCours)).succeeded, isTrue);
    expect((await move(crew.contractor, TaskStatus.bloquee)).succeeded, isFalse,
        reason: 'a reason is required');
    expect(
        (await move(crew.contractor, TaskStatus.bloquee,
                {'blockedReason': 'Livraison en retard'}))
            .succeeded,
        isTrue);
    expect(await crew.architect.notifications(), contains('Tâche bloquée'));
    expect(
        (await move(crew.contractor, TaskStatus.enCours, {'progress': 80}))
            .row!['blockedReason'],
        '');
    expect(
        (await move(crew.contractor, TaskStatus.aValider)).succeeded, isTrue);
    expect(await crew.owner.notifications(), contains('Tâche à valider'));
    expect(
        (await move(crew.contractor, TaskStatus.terminee)).succeeded, isFalse);
    expect((await move(crew.architect, TaskStatus.enCours)).succeeded, isTrue);
    expect(
        await crew.contractor.notifications(), contains('Tâche à reprendre'));
    await move(crew.contractor, TaskStatus.aValider);
    expect((await move(crew.owner, TaskStatus.terminee)).row!['progress'], 100);
  });

  test('an assignee must belong to the site', () async {
    final stranger = await server.person('Zoe');
    final outcome = await crew.owner.create(
        crew.site, EntityType.task, {'title': 'T', 'assigneeId': stranger.id});
    expect(outcome.errors, contains('assigneeId'));
  });

  test('contractors plan only their own interventions', () async {
    Json data(Person who) => {
          'title': 'Coulage',
          'startDate': '2026-05-11',
          'endDate': '2026-05-12',
          'assigneeId': who.id,
        };
    expect(
        (await crew.contractor.create(
                crew.site, EntityType.intervention, data(crew.contractor)))
            .succeeded,
        isTrue);
    expect(
        (await crew.contractor.create(
                crew.site, EntityType.intervention, data(crew.engineer)))
            .succeeded,
        isFalse);
  });

  test('reminds once about work that is due or late', () async {
    await crew.task(crew.owner, {'dueDate': '2026-05-05'});
    await server.app.notifier.sendReminders();
    await server.app.notifier.sendReminders();
    expect(
        (await crew.contractor.notifications())
            .where((t) => t == 'Échéance demain'),
        hasLength(1));
    server.now = DateTime.utc(2026, 5, 8, 9);
    final again = await server.call('POST', '/v1/auth/login', body: {
      'email': crew.contractor.email,
      'password': 'mot de passe solide',
    });
    await server.app.notifier.sendReminders();
    expect(await Person(server, again.json).notifications(),
        contains('Tâche en retard'));
  });

  group('synchronisation', () {
    test('sends only what changed since the cursor', () async {
      final task = await crew.task(crew.owner);
      final first = (await crew.contractor.pull(crew.site))!;
      final cursor = first['cursor'] as int;
      expect(
          ((await crew.contractor.pull(crew.site, cursor))!['records'] as Json),
          isEmpty);
      await crew.owner.delete(EntityType.task, task);
      final next = (await crew.contractor.pull(crew.site, cursor))!;
      final tasks = (next['records'] as Json)['task'] as List;
      expect((tasks.single as Json)['deletedAt'], isNotNull);
    });

    test('repeating an operation changes nothing', () async {
      final task = await crew.task(crew.owner);
      final operation = Operation(
          id: uuid(),
          kind: OperationKind.update,
          type: EntityType.task,
          entityId: task['id'] as String,
          projectId: crew.site,
          baseRev: 1,
          data: {'status': 'enCours'});
      final first = await crew.contractor.send(operation);
      final second = await crew.contractor.send(operation);
      expect(second.toJson(), first.toJson());
      expect(second.row!['rev'], 2);
    });

    test('merges changes to different fields', () async {
      final task = await crew.task(crew.owner);
      await crew.architect
          .update(EntityType.task, task, {'priority': 'critique'});
      final outcome = await crew.contractor
          .update(EntityType.task, task, {'status': 'enCours'});
      expect(outcome.status, OutcomeStatus.merged);
      expect(outcome.row!['priority'], 'critique');
      expect(outcome.row!['status'], 'enCours');
    });

    test('reports a conflict on the same field and leaves it untouched',
        () async {
      final task = await crew.task(crew.owner);
      await crew.architect.update(EntityType.task, task,
          {'status': 'bloquee', 'blockedReason': 'Attente du béton'});
      final outcome = await crew.contractor
          .update(EntityType.task, task, {'status': 'enCours'});
      expect(outcome.status, OutcomeStatus.conflict);
      expect(outcome.conflictingFields, ['status']);
      expect(outcome.row!['status'], 'bloquee');
      // Kept on purpose: sent again from the revision now known.
      final kept = await crew.contractor
          .update(EntityType.task, outcome.row!, {'status': 'enCours'});
      expect(kept.status, OutcomeStatus.applied);
    });
  });

  test('backs up a consistent copy and keeps the newest ones', () async {
    await crew.task(crew.owner);
    final file = await crew.owner.upload(crew.site, 'a.png', pngBytes);
    for (var i = 0; i < 3; i++) {
      server.now = server.now.add(const Duration(minutes: 1));
      await server.app.backups.run();
    }
    final folder = server.app.config.backupDirectory;
    final names = folder.listSync().map((e) => e.path).toList();
    expect(names.where((n) => n.endsWith('.sqlite')), hasLength(2));
    expect(names.where((n) => n.endsWith('.part')), isEmpty);
    expect(folder.listSync(recursive: true).any((e) => e.path.endsWith(file)),
        isTrue);
  });
}
