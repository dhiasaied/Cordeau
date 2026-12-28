import 'dart:async';
import 'dart:io';

import 'package:cordeau_server/cordeau_server.dart';

Future<void> main() async {
  final ServerConfig config;
  try {
    config = ServerConfig.fromEnvironment()..check();
  } on Object catch (error) {
    if (error is! StateError && error is! FormatException) rethrow;
    stderr.writeln(error is StateError ? error.message : error);
    exit(64);
  }
  final app = CordeauApp(config, ServerDatabase.open(config.databaseFile));
  final server = await app.start();
  stdout.writeln('Cordeau listens on ${config.usesTls ? 'https' : 'http'}://'
      '${config.host}:${server.port}, data in ${config.dataDirectory.absolute.path}');

  var stopping = false;
  Future<void> stop(ProcessSignal _) async {
    if (stopping) return;
    stopping = true;
    await app.stop();
    exit(0);
  }

  ProcessSignal.sigint.watch().listen(stop);
  if (!Platform.isWindows) ProcessSignal.sigterm.watch().listen(stop);
}
