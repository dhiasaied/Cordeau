import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';

/// Writes down something seen on site. Works without a connection.
class ObservationForm extends ConsumerWidget {
  const ObservationForm(
      {super.key,
      required this.projectId,
      this.observation,
      this.document,
      this.pin});
  final String projectId;
  final Observation? observation;
  final SiteDocument? document;
  final Offset? pin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(syncEngineProvider);
    return RecordForm(
      title: observation == null
          ? 'Nouvelle observation'
          : "Modifier l'observation",
      type: EntityType.observation,
      projectId: projectId,
      initial: observation?.json ?? const {},
      submitLabel: 'Enregistrer',
      header: document == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Sheet(
                child: Row(children: [
                  const Icon(PhosphorIconsRegular.mapPin),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('Repère placé sur ${document!.title}',
                          style: Type.strong)),
                ]),
              ),
            ),
      lines: const [
        FormLine('title', 'Constat', FormKind.line,
            hint: "Fissure à l'angle de la baie"),
        FormLine('severity', 'Gravité', FormKind.choice),
        FormLine('category', 'Nature', FormKind.choice),
        FormLine('zone', 'Zone', FormKind.line),
        FormLine('assigneeId', 'À traiter par', FormKind.person),
        FormLine('dueDate', 'À traiter avant le', FormKind.day),
        FormLine('description', 'Détails', FormKind.paragraph),
      ],
      onSubmit: (values) async => observation == null
          ? await engine.create(EntityType.observation, projectId, {
              ...values,
              if (document != null && pin != null) ...{
                'documentId': document!.id,
                'pinX': pin!.dx,
                'pinY': pin!.dy,
              },
            })
          : await engine.update(
              EntityType.observation, observation!.json, values),
    );
  }
}
