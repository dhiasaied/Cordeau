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

  /// Which roles succeed at [attempt].
  Future<Set<Role>> allowed(
      Future<Outcome> Function(Person person) attempt) async {
    final roles = <Role>{};
    for (final MapEntry(key: role, value: person) in crew.people.entries) {
      final outcome = await attempt(person);
      if (outcome.succeeded) roles.add(role);
    }
    return roles;
  }

  test('creation follows the matrix, whatever the client sends', () async {
    final samples = <EntityType, (Permission, Json)>{
      EntityType.task: (Permission.taskCreate, {'title': 'T'}),
      EntityType.observation: (
        Permission.observationCreate,
        {'title': 'Fissure'}
      ),
    };
    for (final MapEntry(key: type, value: (permission, data))
        in samples.entries) {
      expect(
          await allowed((p) => p.create(crew.site, type, data)),
          Role.values
              .where((r) => scopeOf(r, permission) != Scope.none)
              .toSet(),
          reason: type.name);
    }
  });

  test('only owner and architect edit any task; an engineer their own',
      () async {
    expect(
        await allowed((p) async => p.update(
            EntityType.task, await crew.task(crew.architect), {'title': 'X'})),
        {Role.maitreOuvrage, Role.architecte});
    final own = await crew.task(crew.engineer);
    expect(
        (await crew.engineer.update(EntityType.task, own, {'title': 'X'}))
            .succeeded,
        isTrue);
  });

  test('strangers cannot learn that a site exists', () async {
    final stranger = await server.person('Zoe');
    final task = await crew.task(crew.owner);
    expect(await stranger.pull(crew.site), isNull);
    final outcome =
        await stranger.update(EntityType.task, task, {'title': 'Volé'});
    expect(outcome.status, OutcomeStatus.rejected);
    expect(outcome.row, isNull);
    expect(
        (await stranger.get('/v1/projects/${crew.site}/history')).status, 404);
    expect((await stranger.get('/v1/projects/${uuid()}/history')).status, 404);
  });

  test('a record cannot be reached through another site', () async {
    final other = await server.person('Zoe');
    final site = (await other
            .post('/v1/projects', {'name': 'Autre', 'role': 'maitreOuvrage'}))
        .json['id'] as String;
    final task = await crew.task(crew.owner);
    final outcome = await other
        .update(EntityType.task, {...task, 'projectId': site}, {'title': 'X'});
    expect(outcome.status, OutcomeStatus.rejected);
    expect(outcome.row, isNull);
  });

  test('protected fields cannot be written', () async {
    for (final field in ['createdBy', 'rev', 'projectId', 'deletedAt']) {
      final outcome = await crew.owner
          .create(crew.site, EntityType.task, {'title': 'T', field: uuid()});
      expect(outcome.errors, contains(field));
    }
  });

  test('invitations respect the inviter, the address and single use', () async {
    final guest = await server.person('Gael');
    final thief = await server.person('Tom');
    Future<Reply> invite(Person by, Role role) => by.post(
        '/v1/projects/${crew.site}/invitations',
        {'email': guest.email, 'role': role.name});
    expect((await invite(crew.contractor, Role.entreprise)).status, 403);
    expect((await invite(crew.architect, Role.maitreOuvrage)).status, 403);
    final code = (await invite(crew.architect, Role.entreprise)).json['code'];
    expect((await thief.post('/v1/invitations/accept', {'code': code})).status,
        422);
    expect((await guest.post('/v1/invitations/accept', {'code': code})).status,
        200);
    expect((await guest.post('/v1/invitations/accept', {'code': code})).status,
        422);
  });

  test('a removed participant loses the site at once', () async {
    final members = await crew.owner.records(crew.site, EntityType.member);
    final contractor =
        members.singleWhere((m) => m['userId'] == crew.contractor.id);
    expect((await crew.architect.delete(EntityType.member, contractor)).status,
        OutcomeStatus.rejected);
    expect((await crew.owner.delete(EntityType.member, contractor)).succeeded,
        isTrue);
    expect(await crew.contractor.pull(crew.site), isNull);
  });

  test('the last project owner cannot leave or step down', () async {
    final members = await crew.owner.records(crew.site, EntityType.member);
    final owner = members.singleWhere((m) => m['userId'] == crew.owner.id);
    expect((await crew.owner.delete(EntityType.member, owner)).status,
        OutcomeStatus.rejected);
    expect(
        (await crew.owner
                .update(EntityType.member, owner, {'role': 'entreprise'}))
            .status,
        OutcomeStatus.rejected);
  });

  group('contracts', () {
    late String file;
    late Json contract;
    setUp(() async {
      file = await crew.owner.upload(crew.site, 'marche.pdf', pdfBytes);
      contract = (await crew.owner.create(crew.site, EntityType.document, {
        'title': 'Marché lot 1',
        'category': 'contrat',
        'fileId': file,
      }))
          .row!;
    });

    test('stay invisible to engineers and contractors', () async {
      expect(await crew.architect.records(crew.site, EntityType.document),
          hasLength(1));
      for (final person in [crew.engineer, crew.contractor]) {
        expect(await person.records(crew.site, EntityType.document), isEmpty);
        expect((await person.get('/v1/files/$file')).status, 404);
        expect((await person.notifications()),
            isNot(contains('Nouveau document')));
        final history =
            (await person.get('/v1/projects/${crew.site}/history')).json;
        expect(history.toString(), isNot(contains('Marché lot 1')));
        final outcome = await person
            .update(EntityType.document, contract, {'title': 'Lu ?'});
        expect(outcome.row, isNull);
      }
      expect((await crew.architect.get('/v1/files/$file')).status, 200);
    });

    test('cannot be exposed by attaching their file elsewhere', () async {
      final outcome =
          await crew.contractor.create(crew.site, EntityType.document, {
        'title': 'Copie',
        'category': 'plan',
        'fileId': file,
      });
      expect(outcome.status, OutcomeStatus.rejected);
    });
  });

  test('files are checked by content and size, and served as attachments',
      () async {
    await crew.contractor
        .upload(crew.site, 'plan.pdf', pngBytes, expected: 422);
    await crew.contractor
        .upload(crew.site, 'script.exe', pdfBytes, expected: 422);
    await crew.contractor.upload(
        crew.site, 'gros.pdf', [...pdfBytes, ...List.filled(300 * 1024, 32)],
        expected: 413);
    final id = await crew.contractor
        .upload(crew.site, r'..\..\étage "1".png', pngBytes);
    final reply = await crew.contractor.get('/v1/files/$id');
    expect(reply.bytes, pngBytes);
    expect(reply.headers['content-disposition'], startsWith('attachment'));
    expect(reply.headers['content-disposition'], isNot(contains('..')));
    // Not attached to anything yet: still private to its author.
    expect((await crew.owner.get('/v1/files/$id')).status, 404);
  });
}
