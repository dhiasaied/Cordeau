import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import 'errors.dart';
import 'passwords.dart';

typedef Clock = DateTime Function();

extension UtcText on DateTime {
  String get iso => toUtc().toIso8601String();
}

/// The person behind a request.
class Caller {
  const Caller(this.user, this.session);
  final UserRow user;
  final SessionRow session;
  String get id => user.id;
  String get deviceId => session.deviceId;
}

class AuthService {
  AuthService(this.db, this.clock,
      {this.hasher = const PasswordHasher(), this.openRegistration = true});

  static const accessLifetime = Duration(minutes: 30);
  static const refreshLifetime = Duration(days: 45);
  static const _wrongLogin = 'E-mail ou mot de passe incorrect.';

  final ServerDatabase db;
  final Clock clock;
  final PasswordHasher hasher;
  final bool openRegistration;
  final _attempts = <String, List<DateTime>>{};
  Future<String>? _decoyHash;

  Future<Json> register(Json body) async {
    final email = _email(body['email']);
    final password = body['password'];
    final name = _line(body['name'], 'name', required: true);
    final problem = checkPassword(password is String ? password : null);
    if (problem != null) {
      throw ApiException.invalid(problem, fields: {'password': problem});
    }
    if (!openRegistration && !await _isInvited(email, body['code'])) {
      throw const ApiException.forbidden(
          "Ce serveur n'accepte que les personnes invitées sur un chantier.");
    }
    final hash = await hasher.hash(password as String);
    final user = UserRow(
      id: const Uuid().v4(),
      email: email,
      name: name,
      company: _line(body['company'], 'company'),
      phone: _line(body['phone'], 'phone'),
      passwordHash: hash,
      createdAt: clock().iso,
    );
    final added = await db.into(db.users).insertReturningOrNull(user,
        onConflict: DoNothing(target: [db.users.email]));
    if (added == null) {
      throw const ApiException.invalid('Un compte existe déjà avec cet e-mail.',
          fields: {'email': 'Un compte existe déjà avec cet e-mail.'});
    }
    return _openSession(user, body['deviceId']);
  }

  Future<bool> _isInvited(String email, Object? code) async {
    if (code is! String) return false;
    final invitation = await (db.select(db.invitations)
          ..where((i) =>
              i.codeHash.equals(hashToken(normaliseCode(code))) &
              i.email.equals(email) &
              i.acceptedAt.isNull() &
              i.expiresAt.isBiggerThanValue(clock().iso)))
        .getSingleOrNull();
    return invitation != null;
  }

  Future<Json> login(Json body, String address) async {
    final email = _email(body['email']);
    final password = body['password'];
    if (password is! String || password.length > 200) {
      throw const ApiException.invalid(_wrongLogin);
    }
    limit('login:$email:$address', 6);
    limit('login:$address', 40);
    final user = await (db.select(db.users)
          ..where((u) => u.email.equals(email)))
        .getSingleOrNull();
    // An unknown address costs the same time as a wrong password.
    final stored =
        user?.passwordHash ?? await (_decoyHash ??= hasher.hash(newToken()));
    final matches = await hasher.verify(password, stored);
    if (user == null || !matches) {
      throw const ApiException(401, 'wrong_login', _wrongLogin);
    }
    _attempts.remove('login:$email:$address');
    return _openSession(user, body['deviceId']);
  }

  /// Refuses the call after [max] calls with the same [key] in 15 minutes.
  void limit(String key, int max) {
    final now = clock();
    final since = now.subtract(const Duration(minutes: 15));
    if (_attempts.length > 10000) {
      _attempts.removeWhere((_, times) => times.last.isBefore(since));
    }
    final recent = (_attempts[key] ?? [])
      ..removeWhere((t) => t.isBefore(since));
    if (recent.length >= max) {
      throw const ApiException(429, 'too_many_attempts',
          'Trop de tentatives. Réessayez dans quelques minutes.');
    }
    _attempts[key] = recent..add(now);
  }

  Future<Json> _openSession(UserRow user, Object? deviceId) async {
    final now = clock();
    final access = newToken();
    final refresh = newToken();
    await (db.delete(db.sessions)
          ..where((s) => s.refreshExpiresAt.isSmallerThanValue(now.iso)))
        .go();
    await db.into(db.sessions).insert(SessionRow(
          id: const Uuid().v4(),
          userId: user.id,
          deviceId: isUuid(deviceId) ? deviceId as String : const Uuid().v4(),
          accessHash: hashToken(access),
          accessExpiresAt: now.add(accessLifetime).iso,
          refreshHash: hashToken(refresh),
          refreshExpiresAt: now.add(refreshLifetime).iso,
          createdAt: now.iso,
        ));
    return _tokens(access, refresh, user);
  }

  Json _tokens(String access, String refresh, UserRow user) => {
        'accessToken': access,
        'refreshToken': refresh,
        'expiresIn': accessLifetime.inSeconds,
        'user': publicUser(user),
      };

  Future<Json> refresh(Object? token) async {
    if (token is! String) throw const ApiException.unauthorized();
    final hash = hashToken(token);
    final now = clock();
    // The answer is computed inside the transaction and thrown outside it,
    // otherwise revoking a stolen session would be rolled back.
    final result = await db.transaction(() async {
      final session = await (db.select(db.sessions)
            ..where((s) =>
                s.refreshHash.equals(hash) |
                s.previousRefreshHash.equals(hash)))
          .getSingleOrNull();
      if (session == null) return null;
      if (session.refreshHash != hash ||
          session.refreshExpiresAt.compareTo(now.iso) < 0) {
        await _drop(session.id);
        return null;
      }
      final access = newToken();
      final next = newToken();
      await db.update(db.sessions).replace(session.copyWith(
            accessHash: hashToken(access),
            accessExpiresAt: now.add(accessLifetime).iso,
            refreshHash: hashToken(next),
            previousRefreshHash: Value(hash),
            refreshExpiresAt: now.add(refreshLifetime).iso,
          ));
      final user = await (db.select(db.users)
            ..where((u) => u.id.equals(session.userId)))
          .getSingle();
      return _tokens(access, next, user);
    });
    if (result == null) throw const ApiException.unauthorized();
    return result;
  }

  Future<Caller> authenticate(String? header) async {
    if (header == null || !header.startsWith('Bearer ')) {
      throw const ApiException.unauthorized();
    }
    final hash = hashToken(header.substring(7).trim());
    final row = await (db.select(db.sessions).join([
      innerJoin(db.users, db.users.id.equalsExp(db.sessions.userId)),
    ])
          ..where(db.sessions.accessHash.equals(hash) &
              db.sessions.accessExpiresAt.isBiggerThanValue(clock().iso)))
        .getSingleOrNull();
    if (row == null) throw const ApiException.unauthorized();
    return Caller(row.readTable(db.users), row.readTable(db.sessions));
  }

  Future<void> logout(Caller caller) => _drop(caller.session.id);

  Future<void> _drop(String sessionId) =>
      (db.delete(db.sessions)..where((s) => s.id.equals(sessionId))).go();

  Future<void> changePassword(Caller caller, Json body) async {
    limit('password:${caller.id}', 6);
    final current = body['currentPassword'];
    final next = body['newPassword'];
    if (current is! String ||
        !await hasher.verify(current, caller.user.passwordHash)) {
      throw const ApiException.invalid('Mot de passe actuel incorrect.',
          fields: {'currentPassword': 'Mot de passe actuel incorrect.'});
    }
    final problem = checkPassword(next is String ? next : null);
    if (problem != null) {
      throw ApiException.invalid(problem, fields: {'newPassword': problem});
    }
    final hash = await hasher.hash(next as String);
    await db.transaction(() async {
      await (db.update(db.users)..where((u) => u.id.equals(caller.id)))
          .write(UsersCompanion(passwordHash: Value(hash)));
      // Every other device has to sign in again.
      await (db.delete(db.sessions)
            ..where((s) =>
                s.userId.equals(caller.id) &
                s.id.equals(caller.session.id).not()))
          .go();
    });
  }
}

Json publicUser(UserRow user) => {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'company': user.company,
      'phone': user.phone,
    };

String normaliseCode(String code) =>
    code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

String _email(Object? value) {
  final problem = checkEmail(value is String ? value : null);
  if (problem != null) {
    throw ApiException.invalid(problem, fields: {'email': problem});
  }
  return (value as String).trim().toLowerCase();
}

/// A single line of text of at most 120 characters.
String _line(Object? value, String field, {bool required = false}) {
  final text = value is String ? value.trim() : '';
  if (required && text.isEmpty) {
    throw ApiException.invalid('Ce champ est obligatoire.',
        fields: {field: 'Ce champ est obligatoire.'});
  }
  if (text.length > 120) {
    throw ApiException.invalid('120 caractères au maximum.',
        fields: {field: '120 caractères au maximum.'});
  }
  return text;
}

String readLine(Object? value, String field, {bool required = false}) =>
    _line(value, field, required: required);
String readEmail(Object? value) => _email(value);
