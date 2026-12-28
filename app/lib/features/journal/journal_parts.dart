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

IconData weatherIcon(Weather weather) => switch (weather) {
      Weather.soleil => PhosphorIconsRegular.sun,
      Weather.nuageux => PhosphorIconsRegular.cloud,
      Weather.pluie => PhosphorIconsRegular.cloudRain,
      Weather.orage => PhosphorIconsRegular.cloudLightning,
      Weather.vent => PhosphorIconsRegular.wind,
      Weather.neige => PhosphorIconsRegular.snowflake,
    };

/// Writes a page of the site journal. Works without a connection.
class JournalForm extends ConsumerWidget {
  const JournalForm({super.key, required this.projectId, this.entry});
  final String projectId;
  final JournalEntry? entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    return RecordForm(
      title: entry == null ? 'Journal du jour' : 'Corriger la page',
      type: EntityType.journalEntry,
      projectId: projectId,
      initial: entry?.json ?? {'date': dayString(today(ref))},
      submitLabel: 'Enregistrer la page',
      lines: const [
        FormLine('date', 'Date', FormKind.day),
        FormLine('weather', 'Météo', FormKind.choice),
        FormLine('temperature', 'Température en °C', FormKind.number),
        FormLine('workforce', 'Effectif présent', FormKind.number),
        FormLine('workDone', 'Travaux réalisés', FormKind.paragraph,
            hint: 'Coffrage des trames D1 à D6'),
        FormLine('deliveries', 'Livraisons', FormKind.paragraph),
        FormLine('incidents', 'Incidents', FormKind.paragraph),
      ],
      onSubmit: (values) async => entry == null
          ? await engine.create(EntityType.journalEntry, projectId, values)
          : await engine.update(EntityType.journalEntry, entry!.json, values),
    );
  }
}

/// The pages of the journal, latest first.
class JournalView extends ConsumerWidget {
  const JournalView({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries =
        watchRecords(ref, EntityType.journalEntry, projectId, JournalEntry.new);
    if (entries == null) return const Loading();
    entries.sort((a, b) => b.value.date == a.value.date
        ? b.value.createdAt.compareTo(a.value.createdAt)
        : b.value.date.compareTo(a.value.date));
    return ListView.separated(
      padding: pagePadding(context, bottom: 110),
      itemCount: entries.isEmpty ? 1 : entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => entries.isEmpty
          ? const EmptyNote(
              icon: PhosphorIconsRegular.notebook,
              title: 'Le journal est vide',
              text: 'Notez les travaux, la météo et les incidents du jour, '
                  'même sans réseau.',
            )
          : _JournalCard(entries[index],
              key: ValueKey(entries[index].value.id)),
    );
  }
}

class _JournalCard extends ConsumerWidget {
  const _JournalCard(this.held, {super.key});
  final Held<JournalEntry> held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final entry = held.value;
    return Sheet(
      onTap: () => context.push(
          recordRoute(entry.projectId, EntityType.journalEntry, entry.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(capitalise(longDay(entry.date)), style: Type.section),
                const SizedBox(height: 2),
                Text(
                    [
                      ref
                          .watch(crewProvider(entry.projectId))
                          .nameOf(entry.createdBy),
                      plural(entry.workforce, 'personne'),
                    ].join(' · '),
                    style: Type.small.copyWith(color: palette.inkSoft)),
              ],
            ),
          ),
          if (entry.temperature != null)
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 3),
              child: Text('${entry.temperature} °C', style: Type.label),
            ),
          Icon(weatherIcon(entry.weather),
              color: palette.accentInk, semanticLabel: entry.weather.label),
        ]),
        const SizedBox(height: 10),
        Text(entry.workDone,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Type.body.copyWith(fontSize: 15)),
        if (entry.incidents.isNotEmpty || held.state.index > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Wrap(spacing: 8, runSpacing: 6, children: [
              if (entry.incidents.isNotEmpty)
                ToneChip('Incident', palette.red,
                    icon: PhosphorIconsBold.warningCircle),
              LocalStateMark(held.state),
            ]),
          ),
      ]),
    );
  }
}
