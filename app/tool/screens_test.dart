// Draws the screens to build/screens, with the demonstration site and the
// real server:
// flutter test tool/screens_test.dart [--plain-name dark]
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cordeau/core/theme/theme_controller.dart';
import 'package:cordeau/data/providers.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/stage.dart';

void main() {
  const phone = Size(412, 892);
  _drawn('phone', phone, (stage, shot) async {
    await stage.signIn('olivia');
    await shot('01-today');
    await stage.tapText('Chantiers');
    await shot('02-sites');
    await stage.go('/chantier/${stage.site}');
    await shot('03-summary');
    for (final (tab, name) in [
      ('Tâches', '04-tasks'),
      ('Planning', '05-schedule'),
      ('Plans', '06-documents'),
      ('Terrain', '07-field'),
    ]) {
      await stage.tapText(tab, last: true);
      await shot(name);
    }
    for (final (section, name) in [
      ('Journal', '08-journal'),
      ('Visites', '09-visits'),
      ('Réunions', '10-meetings'),
    ]) {
      await stage.tapText(section);
      await shot(name);
    }
  });

  _drawn('records', phone, (stage, shot) async {
    await stage.signIn('arthur');
    await shot('01-today');
    final crack = await stage.find1(
        EntityType.observation, "Fissure à l'angle de la baie");
    await stage.goTo(EntityType.observation, crack);
    await shot('02-observation');
    await stage.scroll(700);
    await shot('03-observation-actions');
    await stage.scroll(3000);
    await shot('04-observation-discussion');
    await stage.back();
    final documents = await stage.all(EntityType.document);
    await stage.tester.runAsync(() => stage.container
        .read(syncEngineProvider)
        .files
        .fetch(
            stage.container.read(apiProvider),
            documents.firstWhere((d) => d['versionNumber'] == 2)['fileId']
                as String));
    await stage.goTo(EntityType.document,
        documents.firstWhere((d) => d['versionNumber'] == 2));
    await stage.settle(25);
    await shot('05-document');
    await stage.scroll(650);
    await shot('06-document-versions');
    await stage.back();
    await stage.goTo(EntityType.journalEntry,
        (await stage.all(EntityType.journalEntry)).last);
    await shot('07-journal-page');
    await stage.back();
    await stage.goTo(
        EntityType.meeting, (await stage.all(EntityType.meeting)).first);
    await shot('08-meeting');
    await stage.back();
    await stage.go('/chantier/${stage.site}');
    await stage.scroll(700);
    await shot('09-summary-end');
    await stage.tapText('Historique');
    await stage.settle();
    await shot('10-history');
    await stage.back();
    await stage.tapText('Rapport PDF');
    await stage.tapText('Générer le rapport');
    await stage.settle(20);
    await shot('11-report');
    await stage.back();
    await stage.tapText('Ajouter');
    await shot('12-add');
    await stage.tapText('Page du journal');
    await shot('13-journal-form');
  });

  _drawn('dark', phone, (stage, shot) async {
    stage.container.read(themeProvider.notifier)
      ..pick(const Color(0xFFB8541A))
      ..setMode(ThemeMode.dark);
    await stage.signIn('enzo');
    await shot('01-today');
    await stage.go('/chantier/${stage.site}');
    await shot('02-summary');
    await stage.tapText('Tâches', last: true);
    await shot('03-tasks');
    await stage.tapText('Planning', last: true);
    await shot('04-schedule');
  });

  _drawn('large-text', phone, textScale: 2, (stage, shot) async {
    await stage.signIn('olivia');
    await shot('01-today');
    await stage.go('/chantier/${stage.site}');
    await shot('02-summary');
    await stage.tapText('Tâches', last: true);
    await shot('03-tasks');
    await stage.tapText('Planning', last: true);
    await shot('04-schedule');
    await stage.tapText('Terrain', last: true);
    await shot('05-field');
  });

  _drawn('tablet', const Size(1180, 820), (stage, shot) async {
    await stage.signIn('olivia');
    await shot('01-today');
    await stage.go('/chantier/${stage.site}');
    await shot('02-summary');
    await stage.tapText('Tâches', last: true);
    await shot('03-tasks');
    await stage.tapText('Planning', last: true);
    await shot('04-schedule');
  });
}

void _drawn(String folder, Size size,
    Future<void> Function(Stage stage, Future<void> Function(String) shot) run,
    {double textScale = 1}) {
  testWidgets(folder, (tester) async {
    debugDisableShadows = false;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    try {
      final stage = await Stage.open(tester, size: size);
      await run(stage, (name) => capture(tester, '$folder/$name'));
    } finally {
      debugDisableShadows = true;
    }
  });
}

/// Saves what is on screen, after letting images finish.
Future<void> capture(WidgetTester tester, String name) async {
  for (var i = 0; i < 8; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 150));
  }
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('build/screens/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}
