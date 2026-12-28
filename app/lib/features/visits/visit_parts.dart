import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';

Tone visitTone(Palette palette, VisitStatus status) =>
    status == VisitStatus.effectuee ? palette.green : palette.blue;

class VisitForm extends ConsumerWidget {
  const VisitForm({super.key, required this.projectId, this.visit});
  final String projectId;
  final Visit? visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    return RecordForm(
      title: visit == null ? 'Nouvelle visite' : 'Modifier la visite',
      type: EntityType.visit,
      projectId: projectId,
      initial: visit?.json ?? {'date': dayString(today(ref))},
      submitLabel: 'Enregistrer',
      lines: const [
        FormLine('purpose', 'Objet', FormKind.line,
            hint: 'Contrôle avant coulage'),
        FormLine('date', 'Date', FormKind.day),
        FormLine('status', 'Statut', FormKind.choice),
        FormLine('attendees', 'Personnes présentes', FormKind.paragraph),
        FormLine('findings', 'Constats', FormKind.paragraph),
      ],
      onSubmit: (values) async => visit == null
          ? await engine.create(EntityType.visit, projectId, values)
          : await engine.update(EntityType.visit, visit!.json, values),
    );
  }
}

class VisitsView extends ConsumerWidget {
  const VisitsView({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.visit, projectId, Visit.new);
    if (all == null) return const Loading();
    final palette = Palette.of(context);
    final visits = [for (final v in all) v.value];
    final planned = visits
        .where((v) => v.status == VisitStatus.planifiee)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final done = visits.where((v) => v.status == VisitStatus.effectuee).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return ListView(padding: pagePadding(context, bottom: 110), children: [
      if (visits.isEmpty)
        const EmptyNote(
          icon: PhosphorIconsRegular.footprints,
          title: 'Aucune visite',
          text: 'Planifiez une visite : tous les intervenants seront prévenus.',
        ),
      for (final (title, list) in [('À venir', planned), ('Passées', done)])
        if (list.isNotEmpty) ...[
          SectionTitle(title),
          SheetList(children: [
            for (final visit in list)
              ListTile(
                minTileHeight: 70,
                leading: Icon(PhosphorIconsRegular.footprints,
                    size: 28, color: visitTone(palette, visit.status).ink),
                title: Text(visit.purpose, style: Type.strong),
                subtitle: Text(capitalise(longDay(visit.date))),
                trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
                onTap: () => context
                    .push(recordRoute(projectId, EntityType.visit, visit.id)),
              ),
          ]),
        ],
    ]);
  }
}
