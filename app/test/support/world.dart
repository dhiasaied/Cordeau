import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cordeau/data/api_client.dart';
import 'package:cordeau/data/file_cache.dart';
import 'package:cordeau/data/local_database.dart';
import 'package:cordeau/data/sync_engine.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:cordeau_server/cordeau_server.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

String uuid() => const Uuid().v4();

/// A real picture of one pixel.
final pngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

/// A network that can be cut, before or after the server has answered.
class TestNetwork extends http.BaseClient {
  final _inner = IOClient(HttpClient());
  bool up = true;

  /// Loses the next answer after the server has done the work.
  bool loseNextAnswer = false;

  /// How many of the next uploads break on the way.
  int loseUploads = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!up) throw http.ClientException('offline', request.url);
    if (loseUploads > 0 && request.headers.containsKey('x-file-name')) {
      loseUploads--;
      throw http.ClientException('connection lost', request.url);
    }
    // Widget tests fake time: real traffic has to happen outside their zone.
    final response = await Zone.root.run(() async {
      final answer = await _inner.send(request);
      final bytes = await answer.stream.toBytes();
      return http.StreamedResponse(Stream.value(bytes), answer.statusCode,
          headers: answer.headers, request: request);
    });
    if (loseNextAnswer && request.url.path.endsWith('/operations')) {
      loseNextAnswer = false;
      await response.stream.drain<void>();
      throw http.ClientException('connection lost', request.url);
    }
    return response;
  }

  @override
  void close() => _inner.close();
}

/// The real server on a loopback port.
class World {
  World._(this.server, this.address, this.folder);

  static Future<World> start() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    loadSystemSqlite();
    final folder = Directory.systemTemp.createTempSync('cordeau_app');
    final config = ServerConfig(
        dataDirectory: Directory(p.join(folder.path, 'server')), port: 0);
    config.dataDirectory.createSync();
    final server = CordeauApp(
      config,
      ServerDatabase(
          NativeDatabase(config.databaseFile, setup: configureConnection)),
      hasher: const PasswordHasher(memoryKb: 64, iterations: 1),
    );
    final http = await server.start();
    final world = World._(server, 'http://127.0.0.1:${http.port}', folder);
    addTearDown(() async {
      for (final device in world._devices) {
        await device.engine.close();
        await device.engine.db.close();
        device.network.close();
      }
      await server.stop();
      folder.deleteSync(recursive: true);
    });
    return world;
  }

  final CordeauApp server;
  final String address;
  final Directory folder;
  final _devices = <Device>[];

  Future<Device> device(String name, {bool signIn = false}) async {
    final network = TestNetwork();
    final entrance = ApiClient(server: address, client: network);
    final session =
        await entrance.post(signIn ? '/v1/auth/login' : '/v1/auth/register', {
      'name': name,
      'email': '${name.toLowerCase()}@exemple.fr',
      'password': 'mot de passe solide',
      'deviceId': uuid(),
    });
    final user = session['user'] as Json;
    final id = _devices.length;
    final device = Device(
      user['email'] as String,
      network,
      SyncEngine(
        db: LocalDatabase(NativeDatabase.memory()),
        api: ApiClient(
          server: address,
          client: network,
          tokens: Tokens(session['accessToken'] as String,
              session['refreshToken'] as String),
        ),
        files: FileCache(Directory(p.join(folder.path, 'device$id'))),
        userId: user['id'] as String,
      ),
    );
    _devices.add(device);
    return device;
  }

  /// An owner, an architect and a contractor on one site with one task,
  /// all synced.
  Future<Scene> scene() async {
    final owner = await device('Olivia');
    final architect = await device('Arthur');
    final contractor = await device('Enzo');
    final site = await owner.engine.api.post('/v1/projects',
        {'name': 'Médiathèque des Tilleuls', 'role': 'maitreOuvrage'});
    final id = site['id'] as String;
    for (final (guest, role) in [
      (architect, Role.architecte),
      (contractor, Role.entreprise),
    ]) {
      final invitation = await owner.engine.api.post(
          '/v1/projects/$id/invitations',
          {'email': guest.email, 'role': role.name});
      await guest.engine.api
          .post('/v1/invitations/accept', {'code': invitation['code']});
    }
    await architect.engine.sync();
    final task = await architect.engine.create(EntityType.task, id, {
      'title': 'Couler la dalle',
      'assigneeId': contractor.engine.userId,
    });
    for (final device in [owner, architect, contractor]) {
      await device.engine.sync();
    }
    return Scene(this, id, task, owner, architect, contractor);
  }
}

class Scene {
  Scene(this.world, this.site, this.task, this.owner, this.architect,
      this.contractor);
  final World world;
  final String site;
  final String task;
  final Device owner;
  final Device architect;
  final Device contractor;
}

class Device {
  Device(this.email, this.network, this.engine);
  final String email;
  final TestNetwork network;
  final SyncEngine engine;

  Future<Json> read(EntityType type, String id) async =>
      (await engine.read(type, id))!;

  Future<List<Json>> all(EntityType type) async {
    final rows = await (engine.db.select(engine.db.records)
          ..where((r) => r.type.equals(type.name)))
        .get();
    return [for (final r in rows) (await engine.read(type, r.id))!];
  }

  Future<LocalState> stateOf(String id) async =>
      (await (engine.db.select(engine.db.records)
                ..where((r) => r.id.equals(id)))
              .getSingle())
          .state;

  Future<String> addPhoto(String site,
      {EntityType? parentType, String? parentId, List<int>? bytes}) async {
    final file = File(p.join(
        (await Directory.systemTemp.createTemp('cordeau_photo')).path,
        'a.png'));
    await file.writeAsBytes(bytes ?? pngBytes);
    return engine.create(
        EntityType.photo,
        site,
        {
          'caption': 'Avant coulage',
          if (parentType != null) ...{
            'parentType': parentType.name,
            'parentId': parentId,
          },
        },
        file: LocalFile(file, 'a.png'));
  }

  Future<List<OutboxEntry>> outbox() =>
      engine.db.select(engine.db.outbox).get();

  Future<void> move(String task, String status, [Json more = const {}]) async =>
      engine.update(EntityType.task, await read(EntityType.task, task),
          {'status': status, ...more});
}
