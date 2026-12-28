import 'dart:io';

import 'package:cordeau_server/cordeau_server.dart';

/// Creates the demonstration site on an empty server.
Future<void> main() async {
  final config = ServerConfig.fromEnvironment();
  final app = CordeauApp(config, ServerDatabase.open(config.databaseFile));
  final users = await app.db.select(app.db.users).get();
  if (users.isNotEmpty) {
    stderr.writeln('This server already has accounts; nothing was added.');
    await app.stop();
    exit(65);
  }
  await DemoSite(app, Directory('assets')).fill();
  await app.stop();
  stdout.writeln('Demonstration site created. Accounts and password are '
      'listed in lib/src/demo.dart.');
}
