import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';
import '../activity/record_extras.dart';
import 'visit_parts.dart';

class VisitPage extends ConsumerWidget {
  const VisitPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.visit, projectId, Visit.new);
    final visit = all?.where((v) => v.value.id == id).firstOrNull?.value;
    if (visit == null) return MissingPage(loading: all == null);
    final canEdit = ref
            .watch(accessProvider(projectId))
            ?.can(Permission.visitManage, visit.json) ??
        false;
    void edit() => open(context, VisitForm(projectId: projectId, visit: visit));
    return Scaffold(
      appBar: AppBar(title: const Text('Visite'), actions: [
        if (canEdit) ...[
          IconButton(
              tooltip: 'Modifier',
              icon: const Icon(PhosphorIconsRegular.pencilSimple),
              onPressed: edit),
          IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(PhosphorIconsRegular.trash),
              onPressed: () => deleteRecord(context, ref, EntityType.visit,
                  visit, 'Supprimer cette visite ?')),
        ],
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(visit.purpose, style: Type.title),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: ToneChip(
              visit.status.label, visitTone(Palette.of(context), visit.status)),
        ),
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Date', capitalise(longDay(visit.date))),
          Fact('Organisée par',
              ref.watch(crewProvider(projectId)).nameOf(visit.createdBy)),
          if (visit.attendees.isNotEmpty) Fact('Présents', visit.attendees),
        ]),
        if (visit.findings.isNotEmpty) ...[
          const SectionTitle('Constats'),
          Text(visit.findings, style: Type.body),
        ],
        if (canEdit && visit.status == VisitStatus.planifiee) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: edit,
              icon: const Icon(PhosphorIconsBold.pencilLine),
              label: const Text('Écrire les constats')),
        ],
        ...recordExtras(EntityType.visit, visit),
      ]),
    );
  }
}
