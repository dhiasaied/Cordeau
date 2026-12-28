import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';
import '../activity/record_extras.dart';
import '../settings/outbox_page.dart';
import 'journal_parts.dart';

class JournalPage extends ConsumerWidget {
  const JournalPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        watchRecords(ref, EntityType.journalEntry, projectId, JournalEntry.new);
    final held = all?.where((e) => e.value.id == id).firstOrNull;
    if (held == null) return MissingPage(loading: all == null);
    final entry = held.value;
    final palette = Palette.of(context);
    final canEdit = ref
            .watch(accessProvider(projectId))
            ?.can(Permission.journalEdit, entry.json) ??
        false;
    return Scaffold(
      appBar: AppBar(title: const Text('Journal'), actions: [
        if (canEdit)
          IconButton(
            tooltip: 'Corriger',
            icon: const Icon(PhosphorIconsRegular.pencilSimple),
            onPressed: () =>
                open(context, JournalForm(projectId: projectId, entry: entry)),
          ),
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        if (held.state == LocalState.conflict) const ConflictNote(),
        Text(capitalise(longDay(entry.date)), style: Type.title),
        const SizedBox(height: 10),
        Align(
            alignment: Alignment.centerLeft, child: LocalStateMark(held.state)),
        const SizedBox(height: 8),
        SheetList(children: [
          Fact('Rédigé par',
              ref.watch(crewProvider(projectId)).nameOf(entry.createdBy)),
          Fact(
              'Météo',
              [
                entry.weather.label,
                if (entry.temperature != null) '${entry.temperature} °C',
              ].join(', ')),
          Fact('Effectif présent', '${entry.workforce}'),
        ]),
        const SectionTitle('Travaux réalisés'),
        Text(entry.workDone, style: Type.body),
        if (entry.deliveries.isNotEmpty) ...[
          const SectionTitle('Livraisons'),
          Text(entry.deliveries, style: Type.body),
        ],
        if (entry.incidents.isNotEmpty) ...[
          const SectionTitle('Incidents'),
          Sheet(
            color: palette.red.wash,
            child: SizedBox(
              width: double.infinity,
              child: Text(entry.incidents,
                  style: Type.body.copyWith(color: palette.red.ink)),
            ),
          ),
        ],
        ...recordExtras(EntityType.journalEntry, entry),
      ]),
    );
  }
}
