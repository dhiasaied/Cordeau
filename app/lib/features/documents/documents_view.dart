import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';

IconData documentIcon(DocumentCategory category) => switch (category) {
      DocumentCategory.plan => PhosphorIconsRegular.blueprint,
      DocumentCategory.noteCalcul => PhosphorIconsRegular.mathOperations,
      DocumentCategory.ficheTechnique => PhosphorIconsRegular.clipboardText,
      DocumentCategory.contrat => PhosphorIconsRegular.signature,
      DocumentCategory.doe => PhosphorIconsRegular.archive,
      DocumentCategory.autre => PhosphorIconsRegular.fileText,
    };

String _shelf(DocumentCategory category) => switch (category) {
      DocumentCategory.plan => 'Plans',
      DocumentCategory.noteCalcul => 'Notes de calcul',
      DocumentCategory.ficheTechnique => 'Fiches techniques',
      DocumentCategory.contrat => 'Contrats',
      DocumentCategory.doe => 'Dossiers des ouvrages exécutés',
      DocumentCategory.autre => 'Autres documents',
    };

class DocumentsView extends ConsumerStatefulWidget {
  const DocumentsView({super.key, required this.projectId});
  final String projectId;
  @override
  ConsumerState<DocumentsView> createState() => _DocumentsViewState();
}

class _DocumentsViewState extends ConsumerState<DocumentsView> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final documents = watchRecords(
        ref, EntityType.document, widget.projectId, SiteDocument.new);
    if (documents == null) return const Loading();
    final crew = ref.watch(crewProvider(widget.projectId));
    final palette = Palette.of(context);
    final words = _search.toLowerCase().trim();
    final kept = documents.map((d) => d.value).where((d) =>
        words.isEmpty ||
        d.title.toLowerCase().contains(words) ||
        d.lot.toLowerCase().contains(words));
    return ListView(padding: pagePadding(context, bottom: 110), children: [
      if (documents.length > 4)
        TextField(
          onChanged: (text) => setState(() => _search = text),
          decoration: const InputDecoration(
              hintText: 'Chercher un titre ou un corps d\'état',
              prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass)),
        ),
      if (kept.isEmpty)
        EmptyNote(
          icon: PhosphorIconsRegular.blueprint,
          title: documents.isEmpty ? 'Aucun document' : 'Aucun résultat',
          text: documents.isEmpty
              ? 'Partagez un plan : chacun travaillera sur la même version.'
              : 'Essayez un autre mot.',
        ),
      for (final (index, category) in DocumentCategory.values.indexed)
        if (kept.any((d) => d.category == category))
          Arrive(
            index: index,
            child: Column(children: [
              SectionTitle(_shelf(category)),
              SheetList(children: [
                for (final document
                    in kept.where((d) => d.category == category).toList()
                      ..sort((a, b) => a.title.compareTo(b.title)))
                  ListTile(
                    minTileHeight: 72,
                    leading: Icon(documentIcon(category),
                        size: 30, color: palette.accentInk),
                    title: Text(document.title, style: Type.strong),
                    subtitle: Text([
                      crew.nameOf(document.createdBy),
                      shortDay(document.updatedAt),
                      if (document.lot.isNotEmpty) document.lot,
                    ].join(' · ')),
                    trailing: Text('v${document.versionNumber}',
                        style: Type.label.copyWith(color: palette.inkSoft)),
                    onTap: () => context.push(
                        '/chantier/${widget.projectId}/document/${document.id}'),
                  ),
              ]),
            ]),
          ),
    ]);
  }
}
