@Timeout(Duration(seconds: 40))
library;

import 'package:cordeau/core/theme/palette.dart';
import 'package:cordeau/data/providers.dart';
import 'package:cordeau/features/photos/photo_parts.dart';
import 'package:cordeau/features/settings/chalk_wheel.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/stage.dart';

/// What people do with the app, screen by screen, against the real server.
void main() {
  testWidgets('an architect gives a task that its contractor finds',
      (tester) async {
    final stage = await Stage.open(tester);
    await stage.signIn('arthur');
    await stage.go('/chantier/${stage.site}');
    await stage.tapText('Ajouter');
    await stage.tapText('Tâche');
    await stage.tapText('Créer la tâche');
    expect(find.text('Ce champ est obligatoire.'), findsOneWidget);
    await tester.enterText(
        find.byType(TextField).first, 'Poser les seuils des baies');
    await stage.tapText('Choisir une personne');
    await stage.tapText('Enzo Ferrand');
    await stage.tapText('Créer la tâche');
    await stage.settle(10);
    expect(find.text('Nouvelle tâche'), findsNothing);
    await stage.signOut();

    await stage.signIn('enzo');
    await stage.tapText('Poser les seuils des baies');
    expect(find.text('Changer le statut'), findsOneWidget);
    // Editing the task itself is not a contractor's right.
    expect(find.byTooltip('Modifier'), findsNothing);
  });

  testWidgets('a journal page and a photo written without a network',
      (tester) async {
    final stage = await Stage.open(tester);
    await stage.signIn('enzo');
    await stage.go('/chantier/${stage.site}');
    stage.network.up = false;
    await stage.tapText('Ajouter');
    await stage.tapText('Page du journal');
    await stage.tapText('Pluie');
    await tester.enterText(find.byType(TextField).at(2), 'Bâchage des aciers');
    await stage.tapText('Enregistrer la page');
    await stage.tapText('Terrain', last: true);
    await stage.tapText('Journal');
    expect(find.text('Bâchage des aciers'), findsOneWidget);
    expect(find.text('À envoyer'), findsOneWidget);

    await stage.tapText('Bâchage des aciers');
    await tester.tap(find.bySemanticsLabel('Ajouter une photo'));
    await stage.settle();
    await stage.tapText('Prendre une photo');
    await stage.tapText('Ajouter la photo');
    await stage.settle(10);
    expect(find.byType(PhotoThumb), findsOneWidget);

    stage.network.up = true;
    await stage.sync();
    expect(find.text('À envoyer'), findsNothing);
    final photo = (await stage.all(EntityType.photo)).single;
    expect(photo['rev'], greaterThan(0));
  });

  testWidgets('an observation closes once its actions are validated',
      (tester) async {
    final stage = await Stage.open(tester);
    await stage.signIn('arthur');
    final crack = await stage.find1(
        EntityType.observation, "Fissure à l'angle de la baie");
    await stage.goTo(EntityType.observation, crack);
    await stage.tapText('Valider');
    await stage.tapText('Déclarer réalisée');
    await stage.tapText('Déclarer');
    await stage.tapText('Valider');
    await stage.settle(12);
    expect(find.text('Validée'), findsNWidgets(2));
    await stage.scroll(-3000);
    await stage.tapText("Clôturer l'observation");
    await stage.settle(12);
    final closed = await stage.find1(
        EntityType.observation, "Fissure à l'angle de la baie");
    expect(closed['status'], 'cloturee');
  });

  testWidgets('a contractor sees neither contracts nor the PDF report',
      (tester) async {
    final stage = await Stage.open(tester);
    await stage.signIn('enzo');
    await stage.go('/chantier/${stage.site}');
    expect(find.text('Historique', skipOffstage: false), findsOneWidget);
    expect(find.text('Rapport PDF', skipOffstage: false), findsNothing);
    await stage.tapText('Plans', last: true);
    expect(find.text('Contrats', skipOffstage: false), findsNothing);
    await stage.tapText('Ajouter');
    expect(find.text('Tâche'), findsNothing);
    expect(find.text('Compte rendu de réunion'), findsNothing);
  });

  testWidgets('the chosen colour reaches every screen', (tester) async {
    final stage = await Stage.open(tester);
    await stage.signIn('olivia');
    await stage.tapText('Profil');
    await stage.tapText('Apparence');
    final wheel = find.byType(ChalkWheel);
    Color accent() => Palette.of(tester.element(wheel)).accent;
    final before = accent();
    final box = tester.getRect(wheel);
    await tester.tapAt(Offset(box.center.dx, box.top + box.width * .12));
    await stage.settle();
    final after = accent();
    expect(after, isNot(before));
    await stage.back();
    await stage.tapText("Aujourd'hui");
    final header = tester
        .widgetList<Container>(find.byType(Container))
        .any((c) => c.color == after);
    expect(header, isTrue);
    expect(
        stage.container.read(preferencesProvider).read()['color'], after.argb);
  });

  testWidgets('targets are large and named', (tester) async {
    final stage = await Stage.open(tester);
    final handle = tester.ensureSemantics();
    await stage.signIn('olivia');
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await check();
    await stage.go('/chantier/${stage.site}');
    await check();
    for (final tab in ['Tâches', 'Planning', 'Plans', 'Terrain']) {
      await stage.tapText(tab, last: true);
      await check();
    }
    handle.dispose();
  });
}
