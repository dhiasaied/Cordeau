import 'dart:convert';
import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:cordeau_server/cordeau_server.dart';
import 'package:drift/native.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:uuid/uuid.dart';

String uuid() => const Uuid().v4();

/// Smallest valid files of each kind.
final pngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');
final pdfBytes = utf8.encode('%PDF-1.4\n%%EOF\n');

class Reply {
  Reply(this.status, this.bytes, this.headers);
  final int status;
  final List<int> bytes;
  final Map<String, String> headers;
  Json get json => jsonDecode(utf8.decode(bytes)) as Json;
  String get message => (json['error'] as Json)['message'] as String;
}

/// A complete server on a temporary folder, called through its HTTP handler.
class TestServer {
  TestServer._(this.app, this.folder, this.logs);

  static Future<TestServer> start({bool openRegistration = true}) async {
    loadSystemSqlite();
    final folder = Directory.systemTemp.createTempSync('cordeau_test');
    final config = ServerConfig(
        dataDirectory: folder,
        maxUploadBytes: 200 * 1024,
        backupsKept: 2,
        openRegistration: openRegistration);
    final logs = <String>[];
    late final TestServer server;
    final app = CordeauApp(
      config,
      ServerDatabase(
          NativeDatabase(config.databaseFile, setup: configureConnection)),
      clock: () => server.now,
      hasher: const PasswordHasher(memoryKb: 64, iterations: 1),
      log: logs.add,
    );
    server = TestServer._(app, folder, logs);
    addTearDown(() async {
      await app.stop();
      folder.deleteSync(recursive: true);
      expect(logs, isEmpty, reason: 'the server met unexpected errors');
    });
    return server;
  }

  final CordeauApp app;
  final Directory folder;
  final List<String> logs;
  DateTime now = DateTime.utc(2026, 5, 4, 9);

  Future<Reply> call(String method, String path,
      {Object? body, String? token, Map<String, String>? headers}) async {
    final response = await app.handler(Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body is List<int> ? body : (body == null ? null : jsonEncode(body)),
      headers: {
        if (token != null) 'authorization': 'Bearer $token',
        ...?headers
      },
    ));
    final bytes = [await for (final chunk in response.read()) ...chunk];
    return Reply(response.statusCode, bytes, response.headers);
  }

  Future<Person> person(String name) async {
    final reply = await call('POST', '/v1/auth/register', body: {
      'name': name,
      'email': '$name@exemple.fr'.toLowerCase(),
      'password': 'mot de passe solide',
      'deviceId': uuid(),
    });
    expect(reply.status, 201);
    return Person(this, reply.json);
  }

  /// A site with one person per role.
  Future<Crew> crew() async {
    final owner = await person('Olivia');
    final site = (await owner.post('/v1/projects', {
      'name': 'Médiathèque des Tilleuls',
      'role': 'maitreOuvrage',
    }))
        .json;
    final id = site['id'] as String;
    final crew = Crew(id, {Role.maitreOuvrage: owner});
    for (final (role, name) in [
      (Role.architecte, 'Arthur'),
      (Role.bureauEtudes, 'Basma'),
      (Role.entreprise, 'Enzo'),
    ]) {
      final guest = await person(name);
      await owner.inviteTo(id, guest, role);
      crew.people[role] = guest;
    }
    return crew;
  }
}

class Crew {
  Crew(this.site, this.people);
  final String site;
  final Map<Role, Person> people;
  Person get owner => people[Role.maitreOuvrage]!;
  Person get architect => people[Role.architecte]!;
  Person get engineer => people[Role.bureauEtudes]!;
  Person get contractor => people[Role.entreprise]!;

  Future<Json> task(Person author, [Json data = const {}]) async {
    final outcome = await author.create(site, EntityType.task,
        {'title': 'Couler la dalle', 'assigneeId': contractor.id, ...data});
    expect(outcome.status, OutcomeStatus.applied, reason: outcome.message);
    return outcome.row!;
  }
}

class Person {
  Person(this.server, Json session)
      : token = session['accessToken'] as String,
        refreshToken = session['refreshToken'] as String,
        id = (session['user'] as Json)['id'] as String,
        email = (session['user'] as Json)['email'] as String;

  final TestServer server;
  final String token;
  final String refreshToken;
  final String id;
  final String email;

  Future<Reply> post(String path, Object body) =>
      server.call('POST', path, body: body, token: token);
  Future<Reply> get(String path) => server.call('GET', path, token: token);

  Future<void> inviteTo(String site, Person guest, Role role) async {
    final invitation = await post('/v1/projects/$site/invitations',
        {'email': guest.email, 'role': role.name});
    expect(invitation.status, 201);
    final accepted = await guest
        .post('/v1/invitations/accept', {'code': invitation.json['code']});
    expect(accepted.status, 200, reason: utf8.decode(accepted.bytes));
  }

  Future<Outcome> send(Operation operation) async {
    final reply = await post('/v1/operations', {
      'operations': [operation],
    });
    expect(reply.status, 200, reason: utf8.decode(reply.bytes));
    return Outcome.fromJson((reply.json['outcomes'] as List).single as Json);
  }

  Future<Outcome> create(String site, EntityType type, Json data,
          {String? id}) =>
      send(Operation(
          id: uuid(),
          kind: OperationKind.create,
          type: type,
          entityId: id ?? uuid(),
          projectId: site,
          data: data));

  Future<Outcome> update(EntityType type, Json row, Json changes) =>
      send(Operation(
          id: uuid(),
          kind: OperationKind.update,
          type: type,
          entityId: row['id'] as String,
          projectId: (row['projectId'] ?? row['id']) as String,
          baseRev: row['rev'] as int,
          data: changes));

  Future<Outcome> delete(EntityType type, Json row) => send(Operation(
      id: uuid(),
      kind: OperationKind.delete,
      type: type,
      entityId: row['id'] as String,
      projectId: row['projectId'] as String));

  Future<String> upload(String site, String name, List<int> bytes,
      {int expected = 201}) async {
    final id = uuid();
    final reply = await server.call('POST', '/v1/projects/$site/files/$id',
        body: bytes,
        token: token,
        headers: {'x-file-name': Uri.encodeComponent(name)});
    expect(reply.status, expected, reason: utf8.decode(reply.bytes));
    return id;
  }

  /// The caller's view of [site] after [cursor].
  Future<Json?> pull(String site, [int cursor = 0]) async {
    final reply = await post('/v1/sync', {
      'cursors': {site: cursor},
    });
    expect(reply.status, 200);
    return (reply.json['projects'] as List)
        .cast<Json>()
        .where((p) => (p['project'] as Json)['id'] == site)
        .firstOrNull;
  }

  Future<List<Json>> records(String site, EntityType type) async =>
      (((await pull(site))!['records'] as Json)[type.name] as List? ?? [])
          .cast<Json>();

  Future<List<String>> notifications() async =>
      ((await post('/v1/sync', {})).json['notifications'] as List)
          .map((n) => (n as Json)['title'] as String)
          .toList();
}
