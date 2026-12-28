import 'dart:io';

import 'package:cordeau_server/cordeau_server.dart';

/// Restores a backup. Stop the server first.
void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln('Usage: dart run bin/restore.dart <backup.sqlite>');
    exit(64);
  }
  final backup = File(arguments.single);
  if (!backup.existsSync()) {
    stderr.writeln('No such file: ${backup.path}');
    exit(66);
  }
  final config = ServerConfig.fromEnvironment();
  BackupService.restore(backup, config);
  stdout.writeln('Restored ${backup.path}. The former database was kept '
      'beside it with a ".replaced" ending.');
}
