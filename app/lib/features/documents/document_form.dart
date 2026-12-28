import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';
import '../../data/sync_engine.dart';
import '../tasks/task_form.dart';
import 'file_pick.dart';

/// Drops a new plan or document.
class DocumentForm extends ConsumerStatefulWidget {
  const DocumentForm({super.key, required this.projectId});
  final String projectId;
  @override
  ConsumerState<DocumentForm> createState() => _DocumentFormState();
}

class _DocumentFormState extends ConsumerState<DocumentForm> {
  final _title = TextEditingController();
  final _lot = TextEditingController();
  DocumentCategory _category = DocumentCategory.plan;
  LocalFile? _file;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _lot.dispose();
    super.dispose();
  }

  Future<void> _pick() => attempt(context, () async {
        final file = await pickDocument();
        if (file == null || !mounted) return;
        setState(() {
          _file = file;
          _error = null;
          if (_title.text.isEmpty) {
            _title.text = file.name
                .replaceFirst(RegExp(r'\.[^.]+$'), '')
                .replaceAll('_', ' ');
          }
        });
      });

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Donnez un titre au document.');
      return;
    }
    final navigator = Navigator.of(context);
    await ref.read(syncEngineProvider).create(
        EntityType.document,
        widget.projectId,
        {
          'title': _title.text.trim(),
          'category': _category.name,
          'lot': _lot.text.trim(),
        },
        file: _file);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(accessProvider(widget.projectId));
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau document')),
      body: ListView(padding: pagePadding(context, top: 6), children: [
        FileField(file: _file, onPick: _pick),
        const SizedBox(height: 20),
        TextField(
          controller: _title,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: 'Titre', errorText: _error),
        ),
        const SizedBox(height: 12),
        const Text('Catégorie', style: Type.label),
        const SizedBox(height: 8),
        ChoiceBar<DocumentCategory>(
          values: [
            for (final c in DocumentCategory.values)
              if (access?.canSee(EntityType.document, {'category': c.name}) ??
                  true)
                c,
          ],
          label: (c) => c.label,
          selected: _category,
          onSelected: (c) => setState(() => _category = c),
        ),
        if (_category == DocumentCategory.contrat)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
                "Visible uniquement par le maître d'ouvrage et l'architecte.",
                style: Type.small),
          ),
        const SizedBox(height: 20),
        TextField(
          controller: _lot,
          maxLength: 120,
          decoration: InputDecoration(
              labelText: "Corps d'état",
              hintText: knownLots(ref, widget.projectId).firstOrNull),
        ),
        const SizedBox(height: 16),
        ActionButton(
            label: 'Partager le document',
            icon: PhosphorIconsBold.uploadSimple,
            onPressed: _file == null ? null : _submit),
        const SizedBox(height: 10),
        const Text('Le partage demande une connexion au serveur.',
            textAlign: TextAlign.center, style: Type.small),
      ]),
    );
  }
}

class FileField extends StatelessWidget {
  const FileField({super.key, required this.file, required this.onPick});
  final LocalFile? file;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => Sheet(
        onTap: onPick,
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          Icon(
              file == null
                  ? PhosphorIconsRegular.fileArrowUp
                  : PhosphorIconsFill.fileText,
              size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(file?.name ?? 'Choisir un fichier', style: Type.strong),
                const SizedBox(height: 2),
                Text(
                    file == null
                        ? 'PDF, image, DWG, DXF, DOCX ou XLSX, 40 Mo au maximum'
                        : 'Toucher pour en choisir un autre',
                    style: Type.small),
              ],
            ),
          ),
        ]),
      );
}

/// Opens a stored file with the device's own viewer.
String openFailure(String message) => switch (message) {
      _ when message.toLowerCase().contains('no app') =>
        "Aucune application de cet appareil n'ouvre ce type de fichier.",
      _ => "Le fichier n'a pas pu être ouvert.",
    };

Never failOpening(String message) => throw ApiFailure(0, openFailure(message));
