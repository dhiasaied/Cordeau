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
import 'meeting_parts.dart';

class MeetingPage extends ConsumerWidget {
  const MeetingPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  Future<void> _publish(
      BuildContext context, WidgetRef ref, Meeting meeting) async {
    if (!await confirm(context,
            title: 'Diffuser ce compte rendu ?',
            text: 'Tous les intervenants le recevront. '
                'Il ne pourra plus être modifié.',
            action: 'Diffuser') ||
        !context.mounted) {
      return;
    }
    await attempt(
        context,
        () => ref.read(syncEngineProvider).update(EntityType.meeting,
            meeting.json, {'status': MeetingStatus.diffuse.name}),
        done: 'Compte rendu diffusé.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.meeting, projectId, Meeting.new);
    final meeting = all?.where((m) => m.value.id == id).firstOrNull?.value;
    if (meeting == null) return MissingPage(loading: all == null);
    final palette = Palette.of(context);
    final draft = meeting.status == MeetingStatus.brouillon;
    final canEdit = draft &&
        (ref
                .watch(accessProvider(projectId))
                ?.can(Permission.meetingManage, meeting.json) ??
            false);
    return Scaffold(
      appBar: AppBar(title: const Text('Réunion'), actions: [
        if (canEdit)
          IconButton(
              tooltip: 'Modifier',
              icon: const Icon(PhosphorIconsRegular.pencilSimple),
              onPressed: () => open(context,
                  MeetingForm(projectId: projectId, meeting: meeting))),
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(meeting.subject, style: Type.title),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: ToneChip(
              meeting.status.label, draft ? palette.neutral : palette.green),
        ),
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Date', fullDay(meeting.date)),
          Fact('Rédigé par',
              ref.watch(crewProvider(projectId)).nameOf(meeting.createdBy)),
          if (meeting.attendees.isNotEmpty) Fact('Présents', meeting.attendees),
          if (meeting.nextDate != null)
            Fact('Prochaine réunion', fullDay(meeting.nextDate!)),
        ]),
        if (meeting.decisions.isNotEmpty) ...[
          const SectionTitle('Décisions'),
          Sheet(
              child: SizedBox(
                  width: double.infinity,
                  child: Text(meeting.decisions, style: Type.body))),
        ],
        if (meeting.minutes.isNotEmpty) ...[
          const SectionTitle('Points abordés'),
          Text(meeting.minutes, style: Type.body),
        ],
        if (canEdit) ...[
          const SizedBox(height: 18),
          FilledButton.icon(
              onPressed: () => _publish(context, ref, meeting),
              icon: const Icon(PhosphorIconsBold.paperPlaneTilt),
              label: const Text('Diffuser le compte rendu')),
        ],
        ...recordExtras(EntityType.meeting, meeting),
      ]),
    );
  }
}
