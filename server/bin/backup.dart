import 'dart:io';

import 'package:cordeau_server/cordeau_server.dart';

/// Makes a backup now; safe while the server runs.
Future<void> main() async {
  final config = ServerConfig.fromEnvironment();
  if (!config.databaseFile.existsSync()) {
    stderr.writeln('No database at ${config.databaseFile.absolute.path}');
    exit(66);
  }
  final db = ServerDatabase.open(config.databaseFile);
  final file = await BackupService(db, config, DateTime.now).run();
  await db.close();
  stdout.writeln('Backup written to ${file.absolute.path}');
}
