import 'dart:convert';
import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'api_client.dart';

/// Where secrets rest between two launches: the Android Keystore or the iOS
/// Keychain, or memory in tests.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

class DeviceSecretStore implements SecretStore {
  const DeviceSecretStore();
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device),
  );
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String? value) =>
      _storage.write(key: key, value: value);
}

class MemorySecretStore implements SecretStore {
  final _values = <String, String>{};
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}

/// The signed-in person as this device remembers them.
class Session {
  const Session({
    required this.server,
    required this.user,
    required this.tokens,
  });

  factory Session.fromJson(Json json) => Session(
        server: json['server'] as String,
        user: Profile(json['user'] as Json),
        tokens: Tokens(json['access'] as String, json['refresh'] as String),
      );

  final String server;
  final Profile user;
  final Tokens tokens;

  Session copyWith({Profile? user, Tokens? tokens}) => Session(
      server: server, user: user ?? this.user, tokens: tokens ?? this.tokens);

  Json toJson() => {
        'server': server,
        'user': user.json,
        'access': tokens.access,
        'refresh': tokens.refresh,
      };
}

class Profile {
  const Profile(this.json);
  final Json json;
  String get id => json['id'] as String;
  String get name => json['name'] as String;
  String get email => json['email'] as String;
  String get company => json['company'] as String? ?? '';
  String get phone => json['phone'] as String? ?? '';
}

class SessionStore {
  SessionStore(this.secrets);
  final SecretStore secrets;
  static const _session = 'session';
  static const _device = 'device';

  Future<Session?> load() async {
    final text = await secrets.read(_session);
    return text == null ? null : Session.fromJson(jsonDecode(text) as Json);
  }

  Future<void> save(Session? session) =>
      secrets.write(_session, session == null ? null : jsonEncode(session));

  /// Identifies this device to the server, which uses it to tell a person's
  /// own successive changes from a real conflict.
  Future<String> deviceId() async {
    final known = await secrets.read(_device);
    if (known != null) return known;
    final id = const Uuid().v4();
    await secrets.write(_device, id);
    return id;
  }
}

/// Display choices and the last server address; nothing secret.
class PreferencesFile {
  PreferencesFile(Directory folder)
      : _file = File(p.join(folder.path, 'preferences.json'));
  final File _file;

  Json read() {
    try {
      return jsonDecode(_file.readAsStringSync()) as Json;
    } on Object {
      return {};
    }
  }

  void write(Json changes) {
    _file.parent.createSync(recursive: true);
    _file.writeAsStringSync(jsonEncode({...read(), ...changes}));
  }
}
