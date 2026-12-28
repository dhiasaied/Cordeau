import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';
import '../tasks/task_form.dart';

class InterventionForm extends ConsumerWidget {
  const InterventionForm({super.key, required this.projectId, this.item});
  final String projectId;
  final Intervention? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    final access = ref.watch(accessProvider(projectId));
    // Engineers and contractors plan their own presence only.
    final ownOnly = access != null &&
        scopeOf(access.role, Permission.scheduleManage) == Scope.own;
    final day = dayString(today(ref));
    return RecordForm(
      title: item == null ? 'Nouvelle intervention' : "Modifier l'intervention",
      type: EntityType.intervention,
      projectId: projectId,
      lockedPerson: ownOnly ? access.userId : null,
      initial: item?.json ??
          {
            'startDate': day,
            'endDate': day,
            if (ownOnly) 'assigneeId': access.userId,
          },
      submitLabel: item == null ? 'Planifier' : 'Enregistrer',
      lines: [
        const FormLine('title', 'Intervention', FormKind.line,
            hint: 'Pose des menuiseries'),
        const FormLine('assigneeId', 'Intervenant', FormKind.person),
        const FormLine('startDate', 'Début', FormKind.day),
        const FormLine('endDate', 'Fin', FormKind.day),
        if (item != null) const FormLine('status', 'Statut', FormKind.choice),
        FormLine('lot', "Corps d'état", FormKind.line,
            suggestions: knownLots(ref, projectId)),
        const FormLine('zone', 'Zone', FormKind.line),
        const FormLine('note', 'Précisions', FormKind.paragraph,
            hint: 'Accès, livraisons, engins'),
      ],
      onSubmit: (values) async => item == null
          ? await engine.create(EntityType.intervention, projectId, values)
          : await engine.update(EntityType.intervention, item!.json, values),
    );
  }
}
