import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';

/// Trades already used on a site, offered as suggestions.
List<String> knownLots(WidgetRef ref, String projectId) => {
      for (final m in ref.watch(crewProvider(projectId)).active)
        if (m.lot.isNotEmpty) m.lot,
      for (final t in watchRecords(ref, EntityType.task, projectId, Task.new) ??
          const <Held<Task>>[])
        if (t.value.lot.isNotEmpty) t.value.lot,
    }.toList()
      ..sort();

class TaskForm extends ConsumerWidget {
  const TaskForm({super.key, required this.projectId, this.task});
  final String projectId;
  final Task? task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    return RecordForm(
      title: task == null ? 'Nouvelle tâche' : 'Modifier la tâche',
      type: EntityType.task,
      projectId: projectId,
      initial: task?.json ?? const {},
      submitLabel: task == null ? 'Créer la tâche' : 'Enregistrer',
      lines: [
        const FormLine('title', 'Tâche', FormKind.line,
            hint: 'Couler la dalle du niveau 1'),
        const FormLine('assigneeId', 'Confiée à', FormKind.person),
        const FormLine('priority', 'Priorité', FormKind.choice),
        const FormLine('dueDate', 'Échéance', FormKind.day),
        FormLine('lot', "Corps d'état", FormKind.line,
            hint: 'Gros œuvre', suggestions: knownLots(ref, projectId)),
        const FormLine('zone', 'Zone', FormKind.line,
            hint: 'Bâtiment A, niveau 1'),
        const FormLine('description', 'Consignes', FormKind.paragraph),
      ],
      onSubmit: (values) async => task == null
          ? await engine.create(EntityType.task, projectId, values)
          : await engine.update(EntityType.task, task!.json, values),
    );
  }
}
