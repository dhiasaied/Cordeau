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
import 'intervention_form.dart';

class InterventionPage extends ConsumerWidget {
  const InterventionPage(
      {super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        watchRecords(ref, EntityType.intervention, projectId, Intervention.new);
    final item = all?.where((i) => i.value.id == id).firstOrNull?.value;
    if (item == null) return MissingPage(loading: all == null);
    final palette = Palette.of(context);
    final canEdit = ref
            .watch(accessProvider(projectId))
            ?.can(Permission.scheduleManage, item.json) ??
        false;
    return Scaffold(
      appBar: AppBar(title: const Text('Intervention'), actions: [
        if (canEdit) ...[
          IconButton(
              tooltip: 'Modifier',
              icon: const Icon(PhosphorIconsRegular.pencilSimple),
              onPressed: () => open(
                  context, InterventionForm(projectId: projectId, item: item))),
          IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(PhosphorIconsRegular.trash),
              onPressed: () => deleteRecord(
                  context,
                  ref,
                  EntityType.intervention,
                  item,
                  'Supprimer cette intervention ?')),
        ],
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(item.title, style: Type.title),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: ToneChip(item.status.label, palette.intervention(item.status)),
        ),
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Dates', capitalise(periodText(item.startDate, item.endDate))),
          Fact('Intervenant',
              ref.watch(crewProvider(projectId)).nameOf(item.assigneeId)),
          if (item.lot.isNotEmpty) Fact("Corps d'état", item.lot),
          if (item.zone.isNotEmpty) Fact('Zone', item.zone),
        ]),
        if (item.note.isNotEmpty) ...[
          const SectionTitle('Précisions'),
          Text(item.note, style: Type.body),
        ],
        ...recordExtras(EntityType.intervention, item),
      ]),
    );
  }
}
