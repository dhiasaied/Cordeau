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

class MeetingForm extends ConsumerWidget {
  const MeetingForm({super.key, required this.projectId, this.meeting});
  final String projectId;
  final Meeting? meeting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    return RecordForm(
      title: meeting == null ? 'Nouvelle réunion' : 'Compte rendu',
      type: EntityType.meeting,
      projectId: projectId,
      initial: meeting?.json ?? {'date': dayString(today(ref))},
      submitLabel: 'Enregistrer le brouillon',
      lines: const [
        FormLine('subject', 'Objet', FormKind.line,
            hint: 'Réunion de chantier n° 15'),
        FormLine('date', 'Date', FormKind.day),
        FormLine('attendees', 'Personnes présentes', FormKind.paragraph),
        FormLine('minutes', 'Points abordés', FormKind.paragraph),
        FormLine('decisions', 'Décisions', FormKind.paragraph),
        FormLine('nextDate', 'Prochaine réunion', FormKind.day),
      ],
      onSubmit: (values) async => meeting == null
          ? await engine.create(EntityType.meeting, projectId, values)
          : await engine.update(EntityType.meeting, meeting!.json, values),
    );
  }
}

class MeetingsView extends ConsumerWidget {
  const MeetingsView({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.meeting, projectId, Meeting.new);
    if (all == null) return const Loading();
    final palette = Palette.of(context);
    all.sort((a, b) => b.value.date.compareTo(a.value.date));
    return ListView(padding: pagePadding(context, bottom: 110), children: [
      if (all.isEmpty)
        const EmptyNote(
          icon: PhosphorIconsRegular.usersFour,
          title: 'Aucun compte rendu',
          text: 'Les comptes rendus diffusés apparaîtront ici.',
        )
      else
        SheetList(children: [
          for (final Held(value: meeting) in all)
            ListTile(
              minTileHeight: 72,
              leading: Icon(PhosphorIconsRegular.usersFour,
                  size: 28, color: palette.accentInk),
              title: Text(meeting.subject, style: Type.strong),
              subtitle: Text(fullDay(meeting.date)),
              trailing: meeting.status == MeetingStatus.brouillon
                  ? ToneChip('Brouillon', palette.neutral)
                  : const Icon(PhosphorIconsRegular.caretRight, size: 20),
              onTap: () => context
                  .push(recordRoute(projectId, EntityType.meeting, meeting.id)),
            ),
        ]),
    ]);
  }
}
