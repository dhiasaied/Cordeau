import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';
import '../activity/record_extras.dart';
import '../settings/outbox_page.dart';
import 'task_form.dart';
import 'task_parts.dart';

class TaskPage extends ConsumerWidget {
  const TaskPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.task, projectId, Task.new);
    final held = all?.where((t) => t.value.id == id).firstOrNull;
    if (held == null) return MissingPage(loading: all == null);
    final task = held.value;
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(projectId));
    final crew = ref.watch(crewProvider(projectId));
    final now = today(ref);
    final canEdit = access?.can(Permission.taskEdit, task.json) ?? false;
    final canProgress =
        (access?.can(Permission.taskProgress, task.json) ?? false) &&
            (task.status == TaskStatus.enCours ||
                task.status == TaskStatus.bloquee);
    final next = access == null
        ? const <TaskStatus>[]
        : nextTaskStatuses(access, task.json);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tâche'),
        actions: [
          if (canEdit) ...[
            IconButton(
              tooltip: 'Modifier',
              icon: const Icon(PhosphorIconsRegular.pencilSimple),
              onPressed: () =>
                  open(context, TaskForm(projectId: projectId, task: task)),
            ),
            IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(PhosphorIconsRegular.trash),
              onPressed: () => deleteRecord(context, ref, EntityType.task, task,
                  'Supprimer cette tâche ?'),
            ),
          ],
        ],
      ),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        if (held.state == LocalState.conflict) const ConflictNote(),
        Text(task.title, style: Type.title),
        const SizedBox(height: 14),
        Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TaskStatusChip(task.status),
              PriorityMark(task.priority),
              LocalStateMark(held.state),
            ]),
        if (task.blockedReason.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: palette.red.wash,
                borderRadius: BorderRadius.circular(14)),
            child: Text(task.blockedReason,
                style: Type.body.copyWith(color: palette.red.ink)),
          ),
        const SizedBox(height: 18),
        _Progress(task: task, enabled: canProgress),
        if (next.isNotEmpty) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => showTaskStatusSheet(context, ref, task),
              icon: const Icon(PhosphorIconsBold.arrowsLeftRight),
              label: const Text('Changer le statut'),
            ),
          ),
        ],
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Confiée à', crew.nameOf(task.assigneeId)),
          Fact(
              'Échéance',
              task.dueDate == null
                  ? 'Sans échéance'
                  : '${fullDay(task.dueDate!)}'
                      '${task.isLate(now) ? ' (en retard)' : ''}'),
          if (task.lot.isNotEmpty) Fact("Corps d'état", task.lot),
          if (task.zone.isNotEmpty) Fact('Zone', task.zone),
          Fact('Créée par', crew.nameOf(task.createdBy)),
        ]),
        if (task.description.isNotEmpty) ...[
          const SectionTitle('Consignes'),
          Text(task.description, style: Type.body),
        ],
        ...recordExtras(EntityType.task, task),
      ]),
    );
  }
}

/// The progress cord with a slider under it for the person in charge.
class _Progress extends ConsumerStatefulWidget {
  const _Progress({required this.task, required this.enabled});
  final Task task;
  final bool enabled;
  @override
  ConsumerState<_Progress> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<_Progress> {
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final value = _dragged ?? widget.task.progress.toDouble();
    return Sheet(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${value.round()} %', style: Type.figure.copyWith(fontSize: 40)),
        Cord(
            progress: widget.task.progress / 100,
            color: palette.task(widget.task.status).ink),
        if (widget.enabled)
          Slider(
            value: value,
            max: 100,
            divisions: 20,
            label: '${value.round()} %',
            semanticFormatterCallback: (v) => '${v.round()} pour cent',
            onChanged: (v) => setState(() => _dragged = v),
            onChangeEnd: (v) async {
              await changeTask(
                  context, ref, widget.task, {'progress': v.round()});
              if (mounted) setState(() => _dragged = null);
            },
          ),
      ]),
    );
  }
}
