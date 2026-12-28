import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'config.dart';
import 'db/database.dart';
import 'http/api.dart';
import 'services/auth_service.dart';
import 'services/backup_service.dart';
import 'services/entity_store.dart';
import 'services/file_service.dart';
import 'services/mutation_service.dart';
import 'services/notifier.dart';
import 'services/passwords.dart';
import 'services/project_service.dart';
import 'services/report_service.dart';
import 'services/storage.dart';
import 'services/sync_service.dart';

/// Puts the services together and runs them.
class CordeauApp {
  CordeauApp(
    this.config,
    this.db, {
    Clock? clock,
    PasswordHasher hasher = const PasswordHasher(),
    void Function(String line)? log,
  })  : clock = clock ?? DateTime.now,
        log = log ?? stderr.writeln {
    store = EntityStore(db, this.clock);
    auth = AuthService(db, this.clock,
        hasher: hasher, openRegistration: config.openRegistration);
    notifier = Notifier(db, store, this.clock);
    projects = ProjectService(db, store, notifier, auth);
    mutations = MutationService(db, store, projects, notifier);
    sync = SyncService(db, store, projects);
    final storage =
        FileStorage(config.filesDirectory, maxBytes: config.maxUploadBytes);
    files = FileService(db, store, projects, storage);
    reports =
        ReportService(db, store, projects, storage, assets: config.assets);
    backups = BackupService(db, config, this.clock);
  }

  final ServerConfig config;
  final ServerDatabase db;
  final Clock clock;
  final void Function(String line) log;

  late final EntityStore store;
  late final AuthService auth;
  late final Notifier notifier;
  late final ProjectService projects;
  late final MutationService mutations;
  late final SyncService sync;
  late final FileService files;
  late final ReportService reports;
  late final BackupService backups;

  HttpServer? _server;
  final _timers = <Timer>[];

  Handler get handler => buildApi(this);

  Future<HttpServer> start() async {
    config.check();
    final security = config.usesTls
        ? (SecurityContext()
          ..useCertificateChain(config.certificatePath!)
          ..usePrivateKey(config.privateKeyPath!))
        : null;
    final server = await io.serve(handler, config.host, config.port,
        securityContext: security, poweredByHeader: null);
    server.autoCompress = true;
    _server = server;
    _every(const Duration(hours: 1), 'reminders', notifier.sendReminders);
    _every(config.backupInterval, 'backup', backups.run);
    return server;
  }

  void _every(Duration period, String name, Future<Object?> Function() job) {
    Future<void> run() async {
      try {
        await job();
      } catch (error, stack) {
        log('$name failed: $error\n$stack');
      }
    }

    // Once shortly after the start, then regularly.
    _timers
      ..add(Timer(const Duration(seconds: 10), run))
      ..add(Timer.periodic(period, (_) => run()));
  }

  Future<void> stop() async {
    for (final timer in _timers) {
      timer.cancel();
    }
    await _server?.close(force: true);
    await db.close();
  }
}
