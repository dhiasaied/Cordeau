import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';
import '../photos/photo_parts.dart';
import '../tasks/task_parts.dart';

List<CorrectiveAction> actionsOf(WidgetRef ref, Observation observation) => [
      for (final a in watchRecords(ref, EntityType.correctiveAction,
              observation.projectId, CorrectiveAction.new) ??
          const <Held<CorrectiveAction>>[])
        if (a.value.observationId == observation.id) a.value,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

/// What was asked to fix an observation, and the check of each piece of work.
class ActionsSection extends ConsumerWidget {
  const ActionsSection({super.key, required this.observation});
  final Observation observation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final actions = actionsOf(ref, observation);
    final canAsk = observation.status != ObservationStatus.cloturee &&
        (ref
                .watch(accessProvider(observation.projectId))
                ?.can(Permission.actionCreate) ??
            false);
    if (actions.isEmpty && !canAsk) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('Actions correctives'),
      if (actions.isEmpty)
        Text('Aucune action demandée.',
            style: Type.body.copyWith(color: palette.inkSoft))
      else
        SheetList(children: [
          for (final action in actions)
            _ActionRow(action, key: ValueKey(action.id)),
        ]),
      if (canAsk) ...[
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
              onPressed: () =>
                  open(context, ActionForm(observation: observation)),
              icon: const Icon(PhosphorIconsBold.plus),
              label: const Text('Demander une action')),
        ),
      ],
    ]);
  }
}

class _ActionRow extends ConsumerWidget {
  const _ActionRow(this.action, {super.key});
  final CorrectiveAction action;

  Future<void> _move(BuildContext context, WidgetRef ref, ActionStatus to,
          [Json more = const {}]) =>
      attempt(
          context,
          () => ref.read(syncEngineProvider).update(EntityType.correctiveAction,
              action.json, {'status': to.name, ...more}));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(action.projectId));
    final crew = ref.watch(crewProvider(action.projectId));
    final moves = [
      if (access != null)
        for (final MapEntry(key: to, value: permission)
            in actionMoves[action.status]!.entries)
          if (access.can(permission, action.json)) to,
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(action.description, style: Type.strong),
        const SizedBox(height: 4),
        Text(
            [
              crew.nameOf(action.assigneeId),
              if (action.dueDate != null)
                'avant le ${shortDay(action.dueDate!)}',
            ].join(' · '),
            style: Type.small.copyWith(color: palette.inkSoft)),
        const SizedBox(height: 9),
        ToneChip(action.status.label, palette.action(action.status)),
        if (action.resultNote.isNotEmpty) ...[
          const SizedBox(height: 9),
          Text(action.resultNote, style: Type.body.copyWith(fontSize: 15)),
        ],
        const SizedBox(height: 12),
        PhotoStrip(
            projectId: action.projectId,
            type: EntityType.correctiveAction,
            id: action.id,
            size: 72),
        if (moves.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final to in moves)
              switch (to) {
                ActionStatus.realisee => FilledButton(
                    onPressed: () async {
                      final note = await askText(context,
                          title: 'Action réalisée',
                          label: 'Ce qui a été fait',
                          action: 'Déclarer',
                          optional: true);
                      if (note == null || !context.mounted) return;
                      await _move(context, ref, to,
                          {if (note.isNotEmpty) 'resultNote': note});
                    },
                    child: const Text('Déclarer réalisée')),
                ActionStatus.validee => FilledButton(
                    onPressed: () => _move(context, ref, to),
                    child: const Text('Valider')),
                _ => OutlinedButton(
                    onPressed: () => _move(context, ref, to),
                    child: Text(action.status == ActionStatus.validee
                        ? 'Annuler la validation'
                        : 'Refuser')),
              },
          ]),
        ],
      ]),
    );
  }
}

class ActionForm extends ConsumerWidget {
  const ActionForm({super.key, required this.observation});
  final Observation observation;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RecordForm(
        title: 'Action corrective',
        type: EntityType.correctiveAction,
        projectId: observation.projectId,
        initial: {
          'assigneeId': observation.assigneeId,
          'dueDate': observation.json['dueDate'],
        },
        submitLabel: "Demander l'action",
        lines: const [
          FormLine('description', 'Travail demandé', FormKind.paragraph,
              hint: "Injecter la fissure et reprendre l'enduit"),
          FormLine('assigneeId', 'Confiée à', FormKind.person),
          FormLine('dueDate', 'À réaliser avant le', FormKind.day),
        ],
        onSubmit: (values) => ref.read(syncEngineProvider).create(
            EntityType.correctiveAction,
            observation.projectId,
            {...values, 'observationId': observation.id}),
      );
}
