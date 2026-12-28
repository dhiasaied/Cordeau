import 'package:cordeau/data/api_client.dart';
import 'package:cordeau/data/local_database.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/world.dart';

/// The app's data layer against the real server, over real HTTP.
void main() {
  late Scene scene;
  setUp(() async => scene = await (await World.start()).scene());

  test('a status changed offline reaches the others later', () async {
    final Scene(:contractor, :architect, :task) = scene;
    contractor.network.up = false;
    await contractor.move(task, 'enCours');
    await contractor.move(task, 'enCours', {'progress': 40});
    await contractor.move(task, 'aValider');
    await contractor.engine.sync();
    expect(contractor.engine.status.value.offline, isTrue);
    expect(
        (await contractor.read(EntityType.task, task))['status'], 'aValider');
    expect(await contractor.stateOf(task), LocalState.waiting);
    expect(await contractor.outbox(), hasLength(3));

    contractor.network.up = true;
    await contractor.engine.sync();
    expect(await contractor.outbox(), isEmpty);
    expect(await contractor.stateOf(task), LocalState.synced);
    await architect.engine.sync();
    final seen = await architect.read(EntityType.task, task);
    expect(seen['status'], 'aValider');
    // Asking for the check declares the work done.
    expect(seen['progress'], 100);
  });

  test('a journal page and its photo written offline arrive together',
      () async {
    final Scene(:contractor, :architect, :site) = scene;
    contractor.network.up = false;
    final page = await contractor.engine.create(EntityType.journalEntry, site,
        {'date': '2026-05-06', 'workDone': 'Coffrage des trames D1 à D6'});
    final photo = await contractor.addPhoto(site,
        parentType: EntityType.journalEntry, parentId: page);
    expect(await contractor.outbox(), hasLength(2));
    // Readable at once on the device that wrote them.
    final local = await contractor.read(EntityType.photo, photo);
    expect(contractor.engine.files.at(local['fileId'] as String).existsSync(),
        isTrue);

    contractor.network.up = true;
    await contractor.engine.sync();
    expect(await contractor.outbox(), isEmpty);
    await architect.engine.sync();
    expect((await architect.read(EntityType.photo, photo))['parentId'], page);
    final received = await architect.engine.files
        .fetch(architect.engine.api, local['fileId'] as String);
    expect(await received.readAsBytes(), pngBytes);
  });

  test('a photo cut off during its upload is sent again', () async {
    final Scene(:contractor, :architect, :site) = scene;
    contractor.network.loseUploads = 1;
    final photo = await contractor.addPhoto(site);
    await contractor.engine.sync();
    expect(contractor.engine.status.value.offline, isTrue);
    expect(await contractor.stateOf(photo), LocalState.waiting);
    await contractor.engine.sync();
    expect(await contractor.outbox(), isEmpty);
    await architect.engine.sync();
    expect(await architect.all(EntityType.photo), hasLength(1));
  });

  test('a file that is not a photo is refused without blocking the queue',
      () async {
    final Scene(:contractor, :site) = scene;
    contractor.network.up = false;
    final photo = await contractor.addPhoto(site, bytes: [1, 2, 3, 4]);
    await contractor.engine.create(EntityType.journalEntry, site,
        {'date': '2026-05-06', 'workDone': 'Coffrage'});
    contractor.network.up = true;
    await contractor.engine.sync();
    final left = (await contractor.outbox()).single;
    expect((left.entityId, left.state), (photo, OutboxState.rejected));
    expect(left.message, isNotEmpty);
  });

  test('the same journal page corrected on two devices asks which to keep',
      () async {
    final Scene(:contractor, :site) = scene;
    final page = await contractor.engine.create(EntityType.journalEntry, site,
        {'date': '2026-05-06', 'workDone': 'Coffrage'});
    await contractor.engine.sync();
    final tablet = await scene.world.device('Enzo', signIn: true);
    await tablet.engine.sync();

    contractor.network.up = false;
    await contractor.engine.update(EntityType.journalEntry,
        await contractor.read(EntityType.journalEntry, page), {'workforce': 7});
    await tablet.engine.update(EntityType.journalEntry,
        await tablet.read(EntityType.journalEntry, page), {'workforce': 9});
    await tablet.engine.sync();
    contractor.network.up = true;
    await contractor.engine.sync();
    final entry = (await contractor.outbox()).single;
    expect(entry.state, OutboxState.conflict);
    expect(await contractor.stateOf(page), LocalState.conflict);
    await contractor.engine.keepMine(entry);
    await tablet.engine.sync();
    expect((await tablet.read(EntityType.journalEntry, page))['workforce'], 7);
  });

  test('a message needs the server', () async {
    final Scene(:contractor, :site) = scene;
    contractor.network.up = false;
    await expectLater(
        contractor.engine.create(EntityType.comment, site,
            {'parentType': 'project', 'parentId': site, 'body': 'Bonjour'}),
        throwsA(isA<OfflineFailure>()));
    expect(await contractor.outbox(), isEmpty);
  });

  test('an answer lost on the way does not apply the work twice', () async {
    final Scene(:contractor, :architect, :site) = scene;
    contractor.network.loseNextAnswer = true;
    await contractor.engine
        .create(EntityType.observation, site, {'title': 'Fissure'});
    await contractor.engine.sync();
    await contractor.engine.sync();
    expect(await contractor.outbox(), isEmpty);
    await architect.engine.sync();
    expect(await architect.all(EntityType.observation), hasLength(1));
  });

  test('changes to different fields are merged without a question', () async {
    final Scene(:contractor, :architect, :task) = scene;
    contractor.network.up = false;
    await contractor.move(task, 'enCours');
    await architect.engine.update(EntityType.task,
        await architect.read(EntityType.task, task), {'priority': 'haute'});
    contractor.network.up = true;
    await contractor.engine.sync();
    final row = await contractor.read(EntityType.task, task);
    expect((row['status'], row['priority']), ('enCours', 'haute'));
    expect(await contractor.outbox(), isEmpty);
  });

  group('a conflict', () {
    late OutboxEntry entry;
    setUp(() async {
      final Scene(:contractor, :architect, :task) = scene;
      contractor.network.up = false;
      await contractor.move(task, 'enCours');
      await architect.move(task, 'bloquee', {'blockedReason': 'Attendre'});
      await architect.engine.sync();
      contractor.network.up = true;
      await contractor.engine.sync();
      entry = (await contractor.outbox()).single;
    });

    test('waits for a decision and overwrites nothing', () async {
      final Scene(:contractor, :architect, :task) = scene;
      expect(entry.state, OutboxState.conflict);
      expect(entry.conflictingFields, contains('status'));
      expect(await contractor.stateOf(task), LocalState.conflict);
      await architect.engine.sync();
      expect(
          (await architect.read(EntityType.task, task))['status'], 'bloquee');
    });

    test('can keep this device\'s version', () async {
      final Scene(:contractor, :architect, :task) = scene;
      await contractor.engine.keepMine(entry);
      expect(await contractor.outbox(), isEmpty);
      await architect.engine.sync();
      final row = await architect.read(EntityType.task, task);
      expect((row['status'], row['blockedReason']), ('enCours', ''));
    });

    test('can keep the server\'s version', () async {
      final Scene(:contractor, :task) = scene;
      await contractor.engine.discard(entry);
      expect(
          (await contractor.read(EntityType.task, task))['status'], 'bloquee');
      expect(await contractor.stateOf(task), LocalState.synced);
    });
  });

  test('an entry refused by the server is kept and explained', () async {
    final Scene(:contractor, :architect, :task) = scene;
    contractor.network.up = false;
    await contractor.move(task, 'enCours');
    await architect.engine
        .delete(EntityType.task, await architect.read(EntityType.task, task));
    contractor.network.up = true;
    await contractor.engine.sync();
    final entry = (await contractor.outbox()).single;
    expect(entry.state, OutboxState.rejected);
    expect(entry.message, isNotEmpty);
    expect(await contractor.all(EntityType.task), isEmpty);
  });

  test('what needs the server fails clearly offline and leaves no trace',
      () async {
    final Scene(:architect, :site) = scene;
    architect.network.up = false;
    await expectLater(
        architect.engine.create(EntityType.task, site, {'title': 'T'}),
        throwsA(isA<OfflineFailure>()));
    expect(await architect.outbox(), isEmpty);
    expect(await architect.all(EntityType.task), hasLength(1));
  });

  test('the app refuses beforehand what the role does not allow', () async {
    final Scene(:contractor, :site, :task) = scene;
    await expectLater(
        contractor.engine.create(EntityType.task, site, {'title': 'T'}),
        throwsA(isA<ApiFailure>()));
    await contractor.move(task, 'enCours');
    await contractor.move(task, 'aValider');
    await expectLater(
        contractor.move(task, 'terminee'), throwsA(isA<ApiFailure>()));
  });

  test('losing access erases the site from the device', () async {
    final Scene(:contractor, :owner, :site) = scene;
    await contractor.engine
        .create(EntityType.observation, site, {'title': 'Fissure'});
    await contractor.engine.sync();
    await owner.engine.sync();
    final member = (await owner.all(EntityType.member))
        .singleWhere((m) => m['userId'] == contractor.engine.userId);
    await owner.engine.delete(EntityType.member, member);
    await contractor.engine.sync();
    expect(await contractor.all(EntityType.project), isEmpty);
    expect(await contractor.all(EntityType.observation), isEmpty);
  });

  test('an expired access token is renewed once for parallel calls', () async {
    final Scene(:contractor) = scene;
    final api = contractor.engine.api;
    api.tokens = Tokens('expired', api.tokens!.refresh);
    await Future.wait([
      for (var i = 0; i < 4; i++) api.post('/v1/sync'),
    ]);
    expect(api.tokens!.access, isNot('expired'));
  });

  test('clear HTTP is accepted only for this machine', () {
    expect(checkServerAddress('https://chantier.exemple.fr'), isNull);
    expect(checkServerAddress('http://10.0.2.2:8080'), isNull);
    expect(checkServerAddress('http://chantier.exemple.fr'), isNotNull);
    expect(checkServerAddress('chantier'), isNotNull);
  });
}
