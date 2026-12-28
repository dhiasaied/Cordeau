import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:cordeau_server/cordeau_server.dart';
import 'package:test/test.dart';

import 'harness.dart';

void main() {
  late TestServer server;
  late Crew crew;
  setUp(() async {
    server = await TestServer.start();
    crew = await server.crew();
  });

  /// Creates and checks that it worked.
  Future<Json> made(Person who, EntityType type, Json data) async {
    final outcome = await who.create(crew.site, type, data);
    expect(outcome.succeeded, isTrue, reason: '${outcome.message}');
    return outcome.row!;
  }

  Future<Json> changed(Person who, EntityType type, Json row, Json data) async {
    final outcome = await who.update(type, row, data);
    expect(outcome.succeeded, isTrue, reason: '${outcome.message}');
    return outcome.row!;
  }

  test('field records follow the matrix', () async {
    final samples = <EntityType, (Permission, Json)>{
      EntityType.journalEntry: (
        Permission.journalWrite,
        {'date': '2026-05-04', 'workDone': 'Coffrage'}
      ),
      EntityType.visit: (
        Permission.visitManage,
        {'date': '2026-05-04', 'purpose': 'Contrôle'}
      ),
      EntityType.meeting: (
        Permission.meetingManage,
        {'date': '2026-05-04', 'subject': 'Réunion 1'}
      ),
    };
    for (final MapEntry(key: type, value: (permission, data))
        in samples.entries) {
      for (final MapEntry(key: role, value: person) in crew.people.entries) {
        final outcome = await person.create(crew.site, type, data);
        expect(outcome.succeeded, scopeOf(role, permission) != Scope.none,
            reason: '${type.name} by ${role.name}');
      }
    }
  });

  test('only its author corrects a journal page, and nobody deletes it',
      () async {
    final page = await made(crew.contractor, EntityType.journalEntry,
        {'date': '2026-05-04', 'workDone': 'Coffrage'});
    expect(
        (await crew.architect
                .update(EntityType.journalEntry, page, {'workDone': 'Rien'}))
            .succeeded,
        isFalse);
    expect(
        (await crew.contractor.delete(EntityType.journalEntry, page)).succeeded,
        isFalse);
    await changed(
        crew.contractor, EntityType.journalEntry, page, {'workforce': 8});
  });

  group('versions', () {
    late Json document;
    setUp(() async {
      document = await made(crew.engineer, EntityType.document, {
        'title': 'Coffrage',
        'category': 'plan',
        'fileId': await crew.engineer.upload(crew.site, 'a.pdf', pdfBytes),
      });
    });

    Future<Json> revise(Person who) async =>
        made(who, EntityType.documentVersion, {
          'documentId': document['id'],
          'fileId': await who.upload(crew.site, 'b.pdf', pdfBytes),
          'indice': 'B',
        });

    test('the newest becomes current and the first stays readable', () async {
      final second = await revise(crew.engineer);
      expect(second['number'], 2);
      final current =
          (await crew.contractor.records(crew.site, EntityType.document))
              .single;
      expect(current['versionNumber'], 2);
      expect(current['fileId'], second['fileId']);
      expect(
          (await crew.contractor.get('/v1/files/${document['fileId']}')).status,
          200);
      expect(
          await crew.contractor.notifications(), contains('Version 2 publiée'));
    });

    test('a contractor cannot revise the engineer\'s plan', () async {
      final outcome =
          await crew.contractor.create(crew.site, EntityType.documentVersion, {
        'documentId': document['id'],
        'fileId': await crew.contractor.upload(crew.site, 'x.pdf', pdfBytes),
      });
      expect(outcome.succeeded, isFalse);
    });

    test('a visa is given by architect or engineer, and signed', () async {
      final version =
          (await crew.owner.records(crew.site, EntityType.documentVersion))
              .single;
      for (final person in [crew.owner, crew.contractor]) {
        expect(
            (await person.update(
                    EntityType.documentVersion, version, {'visa': 'approuve'}))
                .succeeded,
            isFalse);
      }
      final signed = await changed(crew.architect, EntityType.documentVersion,
          version, {'visa': 'approuve'});
      expect(signed['visaBy'], crew.architect.id);
      expect(
          (await crew.architect.update(
                  EntityType.documentVersion, signed, {'fileId': uuid()}))
              .succeeded,
          isFalse);
    });
  });

  test('versions and messages of a contract stay hidden with it', () async {
    final contract = await made(crew.owner, EntityType.document, {
      'title': 'Marché',
      'category': 'contrat',
      'fileId': await crew.owner.upload(crew.site, 'm.pdf', pdfBytes),
    });
    await made(crew.owner, EntityType.comment, {
      'parentType': 'document',
      'parentId': contract['id'],
      'body': 'Montant à confirmer',
    });
    expect(await crew.contractor.records(crew.site, EntityType.documentVersion),
        isEmpty);
    expect(
        await crew.contractor.records(crew.site, EntityType.comment), isEmpty);
    expect(
        (await crew.contractor.create(crew.site, EntityType.comment, {
          'parentType': 'document',
          'parentId': contract['id'],
          'body': 'Bonjour',
        }))
            .succeeded,
        isFalse);
    expect(
        (await crew.contractor.get('/v1/projects/${crew.site}/history'))
            .json
            .toString(),
        isNot(contains('Montant')));
  });

  test('an observation closes only once its actions are validated', () async {
    var observation = await made(crew.architect, EntityType.observation,
        {'title': 'Fissure', 'assigneeId': crew.contractor.id});
    var action = await made(crew.architect, EntityType.correctiveAction, {
      'observationId': observation['id'],
      'description': 'Injecter la fissure',
      'assigneeId': crew.contractor.id,
    });
    Future<void> reload() async => observation =
        (await crew.owner.records(crew.site, EntityType.observation)).single;

    await reload();
    expect(observation['status'], 'enTraitement');
    Future<Outcome> close(Person who) =>
        who.update(EntityType.observation, observation, {'status': 'cloturee'});
    expect((await close(crew.owner)).message, contains('pas encore validée'));

    expect(
        (await crew.contractor.update(
                EntityType.correctiveAction, action, {'status': 'validee'}))
            .succeeded,
        isFalse);
    action = await changed(crew.contractor, EntityType.correctiveAction, action,
        {'status': 'realisee', 'resultNote': 'Fait'});
    await reload();
    expect(observation['status'], 'aVerifier');
    expect(
        (await crew.contractor.update(
                EntityType.correctiveAction, action, {'status': 'validee'}))
            .succeeded,
        isFalse);
    action = await changed(crew.architect, EntityType.correctiveAction, action,
        {'status': 'refusee'});
    await reload();
    expect(observation['status'], 'enTraitement');
    action = await changed(crew.contractor, EntityType.correctiveAction, action,
        {'status': 'realisee'});
    await changed(crew.architect, EntityType.correctiveAction, action,
        {'status': 'validee'});
    await reload();
    expect((await close(crew.contractor)).succeeded, isFalse);
    expect((await close(crew.owner)).succeeded, isTrue);
  });

  test('minutes stay private until published, then never change', () async {
    final draft = await made(crew.architect, EntityType.meeting,
        {'date': '2026-05-04', 'subject': 'Réunion 14'});
    expect(
        await crew.contractor.records(crew.site, EntityType.meeting), isEmpty);
    expect(
        await crew.owner.records(crew.site, EntityType.meeting), hasLength(1));
    expect(
        (await crew.contractor.get('/v1/projects/${crew.site}/history'))
            .json
            .toString(),
        isNot(contains('Réunion 14')));
    final published = await changed(
        crew.architect, EntityType.meeting, draft, {'status': 'diffuse'});
    expect(await crew.contractor.records(crew.site, EntityType.meeting),
        hasLength(1));
    expect(await crew.contractor.notifications(),
        contains('Compte rendu diffusé'));
    expect(
        (await crew.architect
                .update(EntityType.meeting, published, {'subject': 'X'}))
            .succeeded,
        isFalse);
  });

  test('photos hang on records of the same site and must be pictures',
      () async {
    final page = await made(crew.contractor, EntityType.journalEntry,
        {'date': '2026-05-04', 'workDone': 'Coffrage'});
    final file = await crew.contractor.upload(crew.site, 'a.png', pngBytes);
    final photo = await made(crew.contractor, EntityType.photo, {
      'fileId': file,
      'parentType': 'journalEntry',
      'parentId': page['id'],
    });
    expect((await crew.owner.get('/v1/files/$file')).status, 200);
    expect((await crew.engineer.delete(EntityType.photo, photo)).succeeded,
        isFalse);
    final pdf = await crew.contractor.upload(crew.site, 'a.pdf', pdfBytes);
    expect(
        (await crew.contractor
                .create(crew.site, EntityType.photo, {'fileId': pdf}))
            .errors,
        contains('fileId'));
    final other = await crew.contractor.upload(crew.site, 'b.png', pngBytes);
    expect(
        (await crew.contractor.create(crew.site, EntityType.photo, {
          'fileId': other,
          'parentType': 'journalEntry',
          'parentId': uuid(),
        }))
            .errors,
        contains('parentId'));
  });

  test('a discussion tells the people concerned, not its author', () async {
    final task = await crew.task(crew.architect);
    await made(crew.contractor, EntityType.comment, {
      'parentType': 'task',
      'parentId': task['id'],
      'body': 'Le béton arrive à 8 h.',
    });
    expect(await crew.architect.notifications(), contains('Enzo a écrit'));
    expect(
        await crew.contractor.notifications(), isNot(contains('Enzo a écrit')));
  });

  test('history keeps who changed what', () async {
    final task = await crew.task(crew.architect);
    await changed(
        crew.contractor, EntityType.task, task, {'status': 'enCours'});
    final entries = ((await crew.owner.get(
                '/v1/projects/${crew.site}/history?entityId=${task['id']}'))
            .json['entries'] as List)
        .cast<Json>();
    expect(entries.map((e) => e['kind']), ['update', 'create']);
    expect(entries.first['actorName'], 'Enzo');
    expect((entries.first['fields'] as Json)['status'], ['aFaire', 'enCours']);
  });

  group('PDF report', () {
    test('is built from a complete site', () async {
      final demoServer = await TestServer.start();
      final demo = DemoSite(demoServer.app, Directory('assets'));
      await demo.fill();
      final session = await demoServer.call('POST', '/v1/auth/login',
          body: {'email': 'olivia@cordeau.example', 'password': demoPassword});
      final olivia = Person(demoServer, session.json);
      final reply = await olivia.get('/v1/projects/${demo.site}/report.pdf');
      expect(reply.status, 200);
      expect(String.fromCharCodes(reply.bytes.take(5)), '%PDF-');
      File('build/report.pdf')
        ..createSync(recursive: true)
        ..writeAsBytesSync(reply.bytes);
    });

    test('is refused to contractors and for impossible periods', () async {
      final path = '/v1/projects/${crew.site}/report.pdf';
      expect((await crew.contractor.get(path)).status, 403);
      expect((await crew.owner.get('$path?from=2026-02-31')).status, 422);
      expect(
          (await crew.owner.get('$path?from=2026-05-02&to=2026-05-01')).status,
          422);
      expect((await crew.owner.get(path)).status, 200);
    });
  });
}
