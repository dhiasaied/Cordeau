import 'dart:io';

import 'package:cordeau/app.dart' as app;
import 'package:cordeau/core/navigation.dart';
import 'package:cordeau/data/local_database.dart';
import 'package:cordeau/data/providers.dart';
import 'package:cordeau/data/session.dart';
import 'package:cordeau/data/sync_engine.dart';
import 'package:cordeau/features/photos/photo_parts.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:cordeau_server/cordeau_server.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;

import 'world.dart';

/// The whole app in a test window, talking to a real server that holds the
/// demonstration site.
class Stage {
  Stage._(this.tester, this.server, this.address, this.site, this.folder,
      this.network);

  static Future<Stage> open(WidgetTester tester,
      {Size size = const Size(412, 892), DateTime? now}) async {
    // The binding replaces HttpClient by one that always fails.
    HttpOverrides.global = null;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _loadFonts();
    await initializeDateFormatting('fr');
    loadSystemSqlite();
    final clock = now ?? DateTime(2026, 5, 6, 10, 20);
    final folder = Directory.systemTemp.createTempSync('cordeau_stage');
    late final Stage stage;
    await tester.runAsync(() async {
      final config = ServerConfig(
          dataDirectory: Directory(p.join(folder.path, 'server'))..createSync(),
          port: 0);
      final server = CordeauApp(
        config,
        ServerDatabase(
            NativeDatabase(config.databaseFile, setup: configureConnection)),
        clock: () => clock,
        hasher: const PasswordHasher(memoryKb: 64, iterations: 1),
      );
      final demo =
          DemoSite(server, Directory(p.join('..', 'server', 'assets')));
      await demo.fill();
      final http = await server.start();
      stage = Stage._(tester, server, 'http://127.0.0.1:${http.port}',
          demo.site, folder, TestNetwork());
    });
    stage.container = ProviderContainer(overrides: [
      appFolderProvider.overrideWithValue(
          Directory(p.join(folder.path, 'app'))..createSync()),
      secretStoreProvider.overrideWithValue(MemorySecretStore()),
      httpClientProvider.overrideWithValue(stage.network),
      clockProvider.overrideWithValue(() => clock),
      autoSyncProvider.overrideWithValue(false),
      photoPickerProvider.overrideWithValue((_) async {
        final file = File(p.join(folder.path, 'photo.png'))
          ..writeAsBytesSync(pngBytes);
        return LocalFile(file, 'photo.png');
      }),
      databaseOpenerProvider
          .overrideWithValue((_) => LocalDatabase(NativeDatabase.memory())),
    ]);
    addTearDown(() => tester.runAsync(() async {
          await tester.pumpWidget(const SizedBox());
          stage.container.dispose();
          stage.network.close();
          await stage.server.stop();
          try {
            folder.deleteSync(recursive: true);
          } on FileSystemException {
            // An image may still be open on Windows.
          }
        }));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: stage.container, child: const app.CordeauApp()));
    await stage.settle();
    return stage;
  }

  final WidgetTester tester;
  final CordeauApp server;
  final String address;
  final String site;
  final Directory folder;
  final TestNetwork network;
  late final ProviderContainer container;

  /// Lets real input and output, then animations, make progress.
  Future<void> settle([int rounds = 6]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 12)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> signIn(String name) async {
    await tester.runAsync(() async {
      await container
          .read(sessionProvider.notifier)
          .login(address, '$name@cordeau.example', demoPassword);
      await container.read(syncEngineProvider).sync();
    });
    await settle(8);
  }

  Future<void> signOut() async {
    await tester
        .runAsync(() => container.read(accountActionsProvider).logout());
    await settle(8);
  }

  /// Not awaited: a round may already be running in the test's own time,
  /// which only moves when the test pumps.
  Future<void> sync() async {
    container.read(syncEngineProvider).sync().ignore();
    await settle(25);
  }

  Future<void> go(String path) async {
    container.read(app.routerProvider).push<void>(path).ignore();
    await settle();
  }

  Future<void> back() async {
    container.read(app.routerProvider).pop();
    await settle();
  }

  Future<void> tapText(String text, {bool last = false}) async {
    final finder = find.text(text);
    // Lists build what is on screen: look further down when needed.
    for (var i = 0; i < 8 && finder.evaluate().isEmpty; i++) {
      await scroll(350);
    }
    final target = last ? finder.last : finder.first;
    await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(target);
    await settle();
  }

  Future<void> goTo(EntityType type, Json row) =>
      go(recordRoute(site, type, row['id'] as String));

  /// Scrolls the page in front by [distance].
  Future<void> scroll(double distance) async {
    // From the margin, where nothing else reacts to a drag.
    await tester.dragFrom(const Offset(8, 480), Offset(0, -distance));
    await settle();
  }

  Future<List<Json>> all(EntityType type) async {
    final engine = container.read(syncEngineProvider);
    final rows = await tester.runAsync(() async => [
          for (final r in await engine.db.select(engine.db.records).get())
            if (r.type == type.name) (await engine.read(type, r.id))!,
        ]);
    return rows!
      ..sort((a, b) =>
          (a['createdAt'] as String).compareTo(b['createdAt'] as String));
  }

  Future<Json> find1(EntityType type, String title) async =>
      (await all(type)).firstWhere((r) => r['title'] == title);
}

bool _fontsLoaded = false;

Future<void> _loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<void> load(String family, Iterable<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
          Future.value(File(file).readAsBytesSync().buffer.asByteData()));
    }
    await loader.load();
  }

  await load('Archivo',
      [400, 500, 600, 700].map((w) => 'assets/fonts/Archivo-$w.ttf'));
  await load('ArchivoLarge',
      [600, 700].map((w) => 'assets/fonts/ArchivoLarge-$w.ttf'));
  final sdk = Platform.environment['FLUTTER_ROOT'];
  if (sdk != null) {
    await load('MaterialIcons', [
      p.join(sdk, 'bin', 'cache', 'artifacts', 'material_fonts',
          'MaterialIcons-Regular.otf'),
    ]);
  }
  // Icon fonts come from the package named in the asset manifest.
  final config = File('.dart_tool/package_config.json').readAsStringSync();
  final root = RegExp(r'"rootUri":\s*"([^"]*phosphor_flutter[^"]*)"')
      .firstMatch(config)!
      .group(1)!;
  final fonts = Directory(p.join(Uri.parse(root).toFilePath(), 'lib', 'fonts'));
  for (final file in fonts.listSync().whereType<File>()) {
    final name = p.basenameWithoutExtension(file.path);
    await load(
        'packages/phosphor_flutter/${phosphorFamily(name)}', [file.path]);
  }
}

String phosphorFamily(String file) => switch (file.toLowerCase()) {
      'phosphor-bold' => 'PhosphorBold',
      'phosphor-fill' => 'PhosphorFill',
      'phosphor-light' => 'PhosphorLight',
      'phosphor-thin' => 'PhosphorThin',
      'phosphor-duotone' => 'PhosphorDuotone',
      _ => 'PhosphorRegular',
    };
