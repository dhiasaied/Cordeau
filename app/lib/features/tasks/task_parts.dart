import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';

/// A task in a list. The mark on the left changes the status without opening
/// the task: the most frequent gesture on site.
class TaskRow extends ConsumerWidget {
  const TaskRow(this.held, {super.key, this.siteName});
  final Held<Task> held;

  /// Shown when tasks of several sites are listed together.
  final String? siteName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final task = held.value;
    final now = today(ref);
    final access = ref.watch(accessProvider(task.projectId));
    final crew = ref.watch(crewProvider(task.projectId));
    final next = access == null
        ? const <TaskStatus>[]
        : nextTaskStatuses(access, task.json);
    final late = task.isLate(now);
    final tone = palette.task(task.status);
    return InkWell(
      onTap: () => context.push('/chantier/${task.projectId}/tache/${task.id}'),
      child: Padding(
        padding: const EdgeInsets.only(left: 4, right: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(
            button: next.isNotEmpty,
            label: 'Statut : ${task.status.label}',
            excludeSemantics: true,
            child: InkResponse(
              radius: 30,
              onTap: next.isEmpty
                  ? null
                  : () => showTaskStatusSheet(context, ref, task),
              child: SizedBox(
                width: 54,
                height: 60,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(taskIcon(task.status),
                      key: ValueKey(task.status), color: tone.ink, size: 28),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      style: Type.strong.copyWith(
                          color: task.status == TaskStatus.terminee
                              ? palette.inkSoft
                              : palette.ink)),
                  const SizedBox(height: 4),
                  Text(
                      [
                        if (siteName != null) siteName!,
                        crew.nameOf(task.assigneeId),
                        if (task.zone.isNotEmpty) task.zone,
                      ].join(' · '),
                      style: Type.small.copyWith(color: palette.inkSoft)),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(task.status.label,
                          style: Type.label.copyWith(color: tone.ink)),
                      if (task.priority.index > Priority.normale.index &&
                          task.status != TaskStatus.terminee)
                        PriorityMark(task.priority),
                      if (task.dueDate != null &&
                          task.status != TaskStatus.terminee)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              late
                                  ? PhosphorIconsBold.warningCircle
                                  : PhosphorIconsRegular.calendarBlank,
                              size: 15,
                              color: late ? palette.red.ink : palette.inkSoft),
                          const SizedBox(width: 4),
                          Text(dueText(task.dueDate!, now),
                              style: Type.label.copyWith(
                                  color: late
                                      ? palette.red.ink
                                      : palette.inkSoft)),
                        ]),
                      LocalStateMark(held.state),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// The verb behind each move, from the point of view of who makes it.
String _verb(TaskStatus from, TaskStatus to) => switch ((from, to)) {
      (TaskStatus.aValider, TaskStatus.enCours) => 'Refuser, à reprendre',
      (TaskStatus.terminee, _) => 'Rouvrir la tâche',
      (TaskStatus.bloquee, TaskStatus.enCours) => 'Reprendre le travail',
      (_, TaskStatus.enCours) => 'Commencer',
      (_, TaskStatus.bloquee) => 'Signaler un blocage',
      (_, TaskStatus.aValider) => 'Demander la validation',
      (_, TaskStatus.terminee) => "Valider l'achèvement",
      (_, TaskStatus.aFaire) => 'Remettre à faire',
    };

Future<void> showTaskStatusSheet(
    BuildContext context, WidgetRef ref, Task task) async {
  final access = ref.read(accessProvider(task.projectId));
  if (access == null) return;
  final to = await showModalBottomSheet<TaskStatus>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final palette = Palette.of(context);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(task.title,
                  textAlign: TextAlign.center, style: Type.section),
            ),
            for (final status in nextTaskStatuses(access, task.json))
              ListTile(
                minTileHeight: 64,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: Icon(taskIcon(status),
                    size: 30, color: palette.task(status).ink),
                title: Text(_verb(task.status, status), style: Type.strong),
                onTap: () => Navigator.pop(context, status),
              ),
          ]),
        ),
      );
    },
  );
  if (to == null || !context.mounted) return;
  String? reason;
  if (to == TaskStatus.bloquee) {
    reason = await askText(context,
        title: "Qu'est-ce qui bloque ?",
        label: 'Motif du blocage',
        action: 'Signaler');
    if (reason == null || !context.mounted) return;
  }
  await changeTask(context, ref, task, {
    'status': to.name,
    if (reason != null) 'blockedReason': reason,
  });
}

Future<bool> changeTask(
    BuildContext context, WidgetRef ref, Task task, Json changes) async {
  final done = await attempt(
      context,
      () => ref
          .read(syncEngineProvider)
          .update(EntityType.task, task.json, changes));
  if (done) await HapticFeedback.lightImpact();
  return done;
}

/// Asks for a short mandatory text; null when cancelled.
Future<String?> askText(BuildContext context,
    {required String title,
    required String label,
    required String action,
    bool optional = false}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _AskText(
        title: title, label: label, action: action, optional: optional),
  );
}

class _AskText extends StatefulWidget {
  const _AskText(
      {required this.title,
      required this.label,
      required this.action,
      required this.optional});
  final String title;
  final String label;
  final String action;
  final bool optional;
  @override
  State<_AskText> createState() => _AskTextState();
}

class _AskTextState extends State<_AskText> {
  final _text = TextEditingController();
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _text,
          autofocus: true,
          maxLength: 500,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: widget.label),
          onChanged: (_) => setState(() {}),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: widget.optional || _text.text.trim().isNotEmpty
                ? () => Navigator.pop(context, _text.text.trim())
                : null,
            child: Text(widget.action),
          ),
        ],
      );
}
