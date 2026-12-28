import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/providers.dart';

const _lines = [
  FormLine('name', 'Nom du chantier', FormKind.line,
      hint: 'Médiathèque des Tilleuls'),
  FormLine('reference', 'Référence', FormKind.line),
  FormLine('address', 'Adresse', FormKind.line),
  FormLine('startDate', 'Début des travaux', FormKind.day),
  FormLine('endDate', 'Fin prévue', FormKind.day),
  FormLine('status', 'Phase', FormKind.choice),
  FormLine('description', 'Description', FormKind.paragraph),
];

class SiteForm extends ConsumerStatefulWidget {
  const SiteForm({super.key, this.site});
  final Project? site;
  @override
  ConsumerState<SiteForm> createState() => _SiteFormState();
}

class _SiteFormState extends ConsumerState<SiteForm> {
  Role _role = Role.maitreOuvrage;

  @override
  Widget build(BuildContext context) {
    final engine = ref.read(syncEngineProvider);
    final site = widget.site;
    return RecordForm(
      title: site == null ? 'Nouveau chantier' : 'Fiche du chantier',
      type: EntityType.project,
      initial: site?.json ?? const {},
      submitLabel: site == null ? 'Ouvrir le chantier' : 'Enregistrer',
      lines: _lines,
      header: site != null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Votre rôle sur ce chantier', style: Type.label),
                  const SizedBox(height: 8),
                  ChoiceBar<Role>(
                    values: founderRoles,
                    label: (r) => r.label,
                    selected: _role,
                    onSelected: (r) => setState(() => _role = r),
                  ),
                ],
              ),
            ),
      onSubmit: (values) async {
        if (site != null) {
          await engine.update(EntityType.project, site.json, values);
        } else {
          await engine.api
              .post('/v1/projects', {...values, 'role': _role.name});
          await engine.sync();
        }
      },
    );
  }
}
