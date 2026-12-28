import 'package:cordeau_server/cordeau_server.dart';
import 'package:test/test.dart';

import 'harness.dart';

void main() {
  test('registers, signs in, refuses a wrong password', () async {
    final server = await TestServer.start();
    final person = await server.person('Lina');
    Future<Reply> login(String password) =>
        server.call('POST', '/v1/auth/login',
            body: {'email': 'LINA@exemple.fr ', 'password': password});
    expect((await login('mot de passe solide')).status, 200);
    expect((await login('autre mot de passe')).status, 401);
    expect((await person.post('/v1/sync', {})).status, 200);
    expect((await server.call('POST', '/v1/sync')).status, 401);
    expect((await server.call('GET', '/v1/nowhere')).status, 401);
  });

  test('stores neither passwords nor tokens in clear', () async {
    final server = await TestServer.start();
    final person = await server.person('Lina');
    final user = await server.app.db.select(server.app.db.users).getSingle();
    expect(user.passwordHash, startsWith(r'argon2id$'));
    final session =
        await server.app.db.select(server.app.db.sessions).getSingle();
    expect(session.accessHash, isNot(person.token));
    expect(session.refreshHash, isNot(person.refreshToken));
  });

  test('slows down password guessing', () async {
    final server = await TestServer.start();
    await server.person('Lina');
    final codes = [
      for (var i = 0; i < 8; i++)
        (await server.call('POST', '/v1/auth/login', body: {
          'email': 'lina@exemple.fr',
          'password': 'essai numero $i',
        }))
            .status,
    ];
    expect(codes.take(6), everyElement(401));
    expect(codes.skip(6), everyElement(429));
    server.now = server.now.add(const Duration(minutes: 16));
    expect(
        (await server.call('POST', '/v1/auth/login', body: {
          'email': 'lina@exemple.fr',
          'password': 'mot de passe solide',
        }))
            .status,
        200);
  });

  test('access expires, refresh rotates, a reused refresh ends the session',
      () async {
    final server = await TestServer.start();
    final person = await server.person('Lina');
    server.now = server.now.add(const Duration(minutes: 31));
    expect((await person.post('/v1/sync', {})).status, 401);

    Future<Reply> refresh(Object? token) =>
        server.call('POST', '/v1/auth/refresh', body: {'refreshToken': token});
    final second = await refresh(person.refreshToken);
    expect(second.status, 200);
    expect((await refresh(person.refreshToken)).status, 401);
    // The thief's reuse also ended the legitimate session.
    expect((await refresh(second.json['refreshToken'])).status, 401);
  });

  test('a new password signs the other devices out', () async {
    final server = await TestServer.start();
    final phone = await server.person('Lina');
    final tablet = Person(
        server,
        (await server.call('POST', '/v1/auth/login', body: {
          'email': phone.email,
          'password': 'mot de passe solide',
        }))
            .json);
    expect(
        (await phone.post('/v1/me/password', {
          'currentPassword': 'mot de passe solide',
          'newPassword': 'un autre secret long',
        }))
            .status,
        204);
    expect((await phone.post('/v1/sync', {})).status, 200);
    expect((await tablet.post('/v1/sync', {})).status, 401);
  });

  test('a closed server accepts only invited people', () async {
    final server = await TestServer.start(openRegistration: false);
    final reply = await server.call('POST', '/v1/auth/register', body: {
      'name': 'X',
      'email': 'x@exemple.fr',
      'password': 'mot de passe solide',
    });
    expect(reply.status, 403);
  });

  test('refuses weak passwords and malformed requests', () async {
    final server = await TestServer.start();
    expect(
        (await server.call('POST', '/v1/auth/register', body: {
          'name': 'X',
          'email': 'x@exemple.fr',
          'password': 'court',
        }))
            .status,
        422);
    expect((await server.call('POST', '/v1/auth/login', body: [1, 2])).status,
        400);
  });

  test('refuses to serve a network in clear', () {
    final open = ServerConfig.fromEnvironment({'CORDEAU_HOST': '0.0.0.0'});
    expect(open.check, throwsStateError);
    ServerConfig.fromEnvironment({
      'CORDEAU_HOST': '0.0.0.0',
      'CORDEAU_ALLOW_PLAIN_HTTP': 'true',
    }).check();
    ServerConfig.fromEnvironment({}).check();
    expect(() => ServerConfig.fromEnvironment({'CORDEAU_PORT': 'abc'}),
        throwsFormatException);
  });

  test('hashes with the production settings in reasonable time', () async {
    const hasher = PasswordHasher();
    final watch = Stopwatch()..start();
    final hash = await hasher.hash('mot de passe solide');
    printOnFailure('${watch.elapsedMilliseconds} ms');
    expect(await hasher.verify('mot de passe solide', hash), isTrue);
    expect(await hasher.verify('mot de passe solidf', hash), isFalse);
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
  });
}
