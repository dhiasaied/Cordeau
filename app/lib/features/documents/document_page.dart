import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/file_cache.dart';
import '../../data/providers.dart';
import '../activity/record_extras.dart';
import 'document_form.dart';
import 'plan_viewer.dart';
import 'versions_section.dart';

/// What the first bytes of a cached file say it is.
enum FileKind {
  picture(''),
  pdf('.pdf'),
  dwg('.dwg'),
  office('.docx'),
  other('.dxf');

  const FileKind(this.extension);
  final String extension;

  static FileKind of(File file) {
    final reader = file.openSync();
    try {
      final head = reader.readSync(12);
      bool starts(List<int> bytes) =>
          head.length >= bytes.length &&
          Iterable<int>.generate(bytes.length)
              .every((i) => head[i] == bytes[i]);
      if (starts([0xFF, 0xD8]) ||
          starts([0x89, 0x50, 0x4E, 0x47]) ||
          starts([0x52, 0x49, 0x46, 0x46])) {
        return picture;
      }
      if (starts([0x25, 0x50, 0x44, 0x46])) return pdf;
      if (starts([0x41, 0x43, 0x31, 0x30])) return dwg;
      if (starts([0x50, 0x4B])) return office;
      return other;
    } finally {
      reader.closeSync();
    }
  }
}

/// Hands a file to the device's own viewer. The cached name is a bare
/// identifier, so the viewer gets a copy with a proper extension.
Future<void> openOutside(File file, String title, FileKind kind) async {
  final name = title.replaceAll(RegExp(r'[^\p{L}\p{N} _-]', unicode: true), '');
  final folder = handoverFolder;
  await folder.create(recursive: true);
  final copy = await file.copy(p.join(
      folder.path, '${name.isEmpty ? 'document' : name}${kind.extension}'));
  final result = await OpenFilex.open(copy.path);
  if (result.type != ResultType.done) failOpening(result.message);
}

class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        watchRecords(ref, EntityType.document, projectId, SiteDocument.new);
    final document = all?.where((d) => d.value.id == id).firstOrNull?.value;
    if (document == null) return MissingPage(loading: all == null);
    final access = ref.watch(accessProvider(projectId));
    final crew = ref.watch(crewProvider(projectId));
    final canRevise =
        access?.can(Permission.documentRevise, document.json) ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(document.category.label), actions: [
        if (canRevise)
          IconButton(
            tooltip: 'Archiver',
            icon: const Icon(PhosphorIconsRegular.trash),
            onPressed: () => deleteRecord(context, ref, EntityType.document,
                document, 'Archiver ce document ?'),
          ),
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(document.title, style: Type.title),
        const SizedBox(height: 16),
        FilePreview(document: document, fileId: document.fileId),
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Version en vigueur', 'Version ${document.versionNumber}'),
          Fact('Mise à jour', fullDay(document.updatedAt)),
          Fact('Déposé par', crew.nameOf(document.createdBy)),
          if (document.lot.isNotEmpty) Fact("Corps d'état", document.lot),
        ]),
        if (document.description.isNotEmpty) ...[
          const SectionTitle('Description'),
          Text(document.description, style: Type.body),
        ],
        VersionsSection(document: document),
        ...recordExtras(EntityType.document, document),
      ]),
    );
  }
}

/// A picture is shown in place with its observations; other formats open
/// in the device's viewer.
class FilePreview extends ConsumerWidget {
  const FilePreview({super.key, required this.document, required this.fileId});
  final SiteDocument document;
  final String fileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(fileProvider(fileId)).when(
            loading: () => const SizedBox(height: 180, child: Loading()),
            error: (error, _) => Sheet(
              child: Column(children: [
                Text(
                    error is OfflineFailure
                        ? "Ce fichier n'a pas encore été ouvert sur cet appareil. Connectez-vous pour le recevoir."
                        : failureText(error),
                    textAlign: TextAlign.center),
                TextButton(
                    onPressed: () => ref.invalidate(fileProvider(fileId)),
                    child: const Text('Réessayer')),
              ]),
            ),
            data: (file) {
              final kind = FileKind.of(file);
              if (kind == FileKind.picture) {
                return PlanPreview(document: document, file: file);
              }
              return ActionButton(
                label: 'Ouvrir le fichier',
                icon: PhosphorIconsBold.arrowSquareOut,
                onPressed: () => openOutside(file, document.title, kind),
              );
            },
          );
}
