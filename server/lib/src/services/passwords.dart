import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/dart.dart';

final _random = Random.secure();

List<int> randomBytes(int length) =>
    List.generate(length, (_) => _random.nextInt(256));

/// A new 256-bit bearer token.
String newToken() => base64Url.encode(randomBytes(32)).replaceAll('=', '');

/// Tokens and invitation codes are long and random, so one fast hash is
/// enough to make a stolen database useless for signing in.
String hashToken(String token) =>
    crypto.sha256.convert(utf8.encode(token)).toString();

/// Ten characters without look-alikes (no 0/O, 1/I/L), easy to dictate.
String newInvitationCode() {
  const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  return List.generate(10, (_) => alphabet[_random.nextInt(alphabet.length)])
      .join();
}

/// Hashes passwords with Argon2id, on another isolate because it takes a
/// good part of a second on purpose.
class PasswordHasher {
  const PasswordHasher({this.memoryKb = 19456, this.iterations = 2});

  final int memoryKb;
  final int iterations;

  Future<String> hash(String password) async {
    final salt = randomBytes(16);
    final key = await _derive(password, salt, memoryKb, iterations);
    return 'argon2id\$$memoryKb\$$iterations\$'
        '${base64.encode(salt)}\$${base64.encode(key)}';
  }

  Future<bool> verify(String password, String stored) async {
    final parts = stored.split(r'$');
    if (parts.length != 5 || parts.first != 'argon2id') return false;
    final expected = base64.decode(parts[4]);
    final actual = await _derive(password, base64.decode(parts[3]),
        int.parse(parts[1]), int.parse(parts[2]));
    var difference = expected.length ^ actual.length;
    for (var i = 0; i < min(expected.length, actual.length); i++) {
      difference |= expected[i] ^ actual[i];
    }
    return difference == 0;
  }

  static Future<List<int>> _derive(
          String password, List<int> salt, int memoryKb, int iterations) =>
      Isolate.run(() async {
        final argon = DartArgon2id(
          memory: memoryKb,
          iterations: iterations,
          parallelism: 1,
          hashLength: 32,
        );
        final key =
            await argon.deriveKeyFromPassword(password: password, nonce: salt);
        return key.extractBytes();
      });
}
