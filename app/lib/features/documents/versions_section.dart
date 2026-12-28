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
import '../../data/api_client.dart';
import '../../data/providers.dart';
import '../../data/sync_engine.dart';
import 'document_form.dart';
import 'document_page.dart';
import 'file_pick.dart';
import 'plan_viewer.dart';

IconData visaIcon(Visa visa) => switch (visa) {
      Visa.enAttente => PhosphorIconsBold.hourglass,
      Visa.approuve => PhosphorIconsFill.checkCircle,
      Visa.approuveReserves => PhosphorIconsFill.warning,
      Visa.refuse => PhosphorIconsFill.xCircle,
    };

/// Every version of a document, the one in force first, with its visa.
class VersionsSection extends ConsumerWidget {
  const VersionsSection({super.key, required this.document});
  final SiteDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(document.projectId));
    final crew = ref.watch(crewProvider(document.projectId));
    final versions = [
      for (final v in watchRecords(ref, EntityType.documentVersion,
              document.projectId, DocumentVersion.new) ??
          const <Held<DocumentVersion>>[])
        if (v.value.documentId == document.id) v.value,
    ]..sort((a, b) => b.number.compareTo(a.number));
    final canRevise =
        access?.can(Permission.documentRevise, document.json) ?? false;
    final canVisa = access?.can(Permission.documentVisa) ?? false;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('Versions'),
      if (versions.isNotEmpty)
        SheetList(children: [
          for (final version in versions)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      [
                        'Version ${version.number}',
                        if (version.indice.isNotEmpty)
                          'indice ${version.indice}',
                      ].join(', '),
                      style: Type.strong),
                  const SizedBox(height: 2),
                  Text(
                      '${crew.nameOf(version.createdBy)} · ${fullDay(version.createdAt)}',
                      style: Type.small.copyWith(color: palette.inkSoft)),
                  if (version.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(version.note, style: Type.body.copyWith(fontSize: 15)),
                  ],
                  const SizedBox(height: 9),
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    if (version.number == document.versionNumber)
                      ToneChip('En vigueur', palette.blue)
                    else
                      ToneChip('Remplacée', palette.neutral),
                    ToneChip(version.visa.label, palette.visa(version.visa),
                        icon: visaIcon(version.visa)),
                  ]),
                  if (version.visaNote.isNotEmpty ||
                      version.visaBy != null) ...[
                    const SizedBox(height: 6),
                    Text(
                        [
                          if (version.visaBy != null)
                            'Visa de ${crew.nameOf(version.visaBy)}',
                          if (version.visaNote.isNotEmpty) version.visaNote,
                        ].join(' : '),
                        style: Type.small),
                  ],
                  Wrap(children: [
                    TextButton(
                      onPressed: () =>
                          _openVersion(context, ref, document, version),
                      child: const Text('Consulter'),
                    ),
                    if (canVisa)
                      TextButton(
                        onPressed: () => open(
                            context,
                            VisaForm(
                                projectId: document.projectId,
                                version: version)),
                        child: Text(version.visa == Visa.enAttente
                            ? 'Donner un visa'
                            : 'Modifier le visa'),
                      ),
                  ]),
                ],
              ),
            ),
        ]),
      if (canRevise) ...[
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
              onPressed: () => open(context, VersionForm(document: document)),
              icon: const Icon(PhosphorIconsBold.uploadSimple),
              label: const Text('Publier une nouvelle version')),
        ),
      ],
    ]);
  }
}

Future<void> _openVersion(BuildContext context, WidgetRef ref,
        SiteDocument document, DocumentVersion version) =>
    attempt(context, () async {
      final file = await ref.read(fileProvider(version.fileId).future);
      final kind = FileKind.of(file);
      if (kind != FileKind.picture) {
        await openOutside(file, '${document.title} v${version.number}', kind);
      } else if (context.mounted) {
        await open(
            context,
            version.number == document.versionNumber
                ? PlanViewer(document: document, file: file)
                // Pins belong to the plan in force, not to older drawings.
                : Scaffold(
                    appBar: AppBar(title: Text('Version ${version.number}')),
                    body: InteractiveViewer(
                        maxScale: 8,
                        child: Center(
                            child: Image.file(file,
                                semanticLabel: document.title)))));
      }
    });

class VersionForm extends ConsumerStatefulWidget {
  const VersionForm({super.key, required this.document});
  final SiteDocument document;
  @override
  ConsumerState<VersionForm> createState() => _VersionFormState();
}

class _VersionFormState extends ConsumerState<VersionForm> {
  LocalFile? _file;

  @override
  Widget build(BuildContext context) => RecordForm(
        title: 'Nouvelle version',
        type: EntityType.documentVersion,
        submitLabel: 'Publier la version',
        header: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: FileField(
            file: _file,
            onPick: () => attempt(context, () async {
              final file = await pickDocument();
              if (file != null && mounted) setState(() => _file = file);
            }),
          ),
        ),
        lines: const [
          FormLine('indice', 'Indice', FormKind.line, hint: 'B'),
          FormLine('note', 'Ce qui change', FormKind.paragraph,
              hint: 'Trémie déplacée de 20 cm vers la file D'),
        ],
        onSubmit: (values) {
          if (_file == null) {
            throw const ApiFailure(
                422, 'Choisissez le fichier de la nouvelle version.');
          }
          return ref.read(syncEngineProvider).create(
              EntityType.documentVersion,
              widget.document.projectId,
              {...values, 'documentId': widget.document.id},
              file: _file);
        },
      );
}

class VisaForm extends ConsumerWidget {
  const VisaForm({super.key, required this.projectId, required this.version});
  final String projectId;
  final DocumentVersion version;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RecordForm(
        title: 'Visa de la version ${version.number}',
        type: EntityType.documentVersion,
        projectId: projectId,
        initial: version.json,
        submitLabel: 'Enregistrer le visa',
        lines: const [
          FormLine('visa', 'Visa', FormKind.choice),
          FormLine('visaNote', 'Réserves ou motif', FormKind.paragraph),
        ],
        onSubmit: (values) => ref
            .read(syncEngineProvider)
            .update(EntityType.documentVersion, version.json, values),
      );
}
