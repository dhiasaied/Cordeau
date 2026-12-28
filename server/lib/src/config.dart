import 'dart:io';

import 'package:path/path.dart' as p;

/// Settings read from the environment. The README lists them.
class ServerConfig {
  const ServerConfig({
    required this.dataDirectory,
    this.host = '127.0.0.1',
    this.port = 8080,
    this.certificatePath,
    this.privateKeyPath,
    this.allowPlainHttp = false,
    this.trustProxy = false,
    this.openRegistration = true,
    this.maxUploadBytes = 40 * 1024 * 1024,
    this.backupInterval = const Duration(hours: 24),
    this.backupsKept = 14,
    this.assetsPath = 'assets',
  });

  factory ServerConfig.fromEnvironment([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    int number(String key, int fallback) {
      final raw = env[key];
      if (raw == null || raw.isEmpty) return fallback;
      final value = int.tryParse(raw);
      if (value == null || value <= 0) {
        throw FormatException('$key must be a positive whole number', raw);
      }
      return value;
    }

    bool flag(String key, bool fallback) => switch (env[key]?.toLowerCase()) {
          null || '' => fallback,
          'true' || '1' => true,
          'false' || '0' => false,
          final other =>
            throw FormatException('$key must be true or false', other),
        };

    return ServerConfig(
      dataDirectory: Directory(env['CORDEAU_DATA'] ?? 'data'),
      host: env['CORDEAU_HOST'] ?? '127.0.0.1',
      port: number('CORDEAU_PORT', 8080),
      certificatePath: env['CORDEAU_TLS_CERT'],
      privateKeyPath: env['CORDEAU_TLS_KEY'],
      allowPlainHttp: flag('CORDEAU_ALLOW_PLAIN_HTTP', false),
      trustProxy: flag('CORDEAU_TRUST_PROXY', false),
      openRegistration: flag('CORDEAU_OPEN_REGISTRATION', true),
      maxUploadBytes: number('CORDEAU_MAX_UPLOAD_MB', 40) * 1024 * 1024,
      backupInterval: Duration(hours: number('CORDEAU_BACKUP_HOURS', 24)),
      backupsKept: number('CORDEAU_BACKUPS_KEPT', 14),
      assetsPath: env['CORDEAU_ASSETS'] ?? 'assets',
    );
  }

  final Directory dataDirectory;
  final String host;
  final int port;
  final String? certificatePath;
  final String? privateKeyPath;

  /// Accepts unencrypted connections from other machines. Meant for a TLS
  /// proxy in front of the server, or a closed test network.
  final bool allowPlainHttp;
  final bool trustProxy;
  final bool openRegistration;
  final int maxUploadBytes;
  final Duration backupInterval;
  final int backupsKept;

  /// Fonts of the PDF reports.
  final String assetsPath;
  Directory get assets => Directory(assetsPath);

  File get databaseFile => File(p.join(dataDirectory.path, 'cordeau.sqlite'));
  Directory get filesDirectory =>
      Directory(p.join(dataDirectory.path, 'files'));
  Directory get backupDirectory =>
      Directory(p.join(dataDirectory.path, 'backups'));

  bool get usesTls => certificatePath != null && privateKeyPath != null;
  bool get isLoopback =>
      host == 'localhost' ||
      (InternetAddress.tryParse(host)?.isLoopback ?? false);

  /// Refuses a setup that would send passwords in clear over a network.
  void check() {
    if ((certificatePath == null) != (privateKeyPath == null)) {
      throw StateError(
          'CORDEAU_TLS_CERT and CORDEAU_TLS_KEY must be given together.');
    }
    if (!usesTls && !isLoopback && !allowPlainHttp) {
      throw StateError('Refusing to listen on $host without TLS. '
          'Set CORDEAU_TLS_CERT and CORDEAU_TLS_KEY, or, behind a TLS proxy '
          'or on a closed test network, CORDEAU_ALLOW_PLAIN_HTTP=true.');
    }
  }
}
