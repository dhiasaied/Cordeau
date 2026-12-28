import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';
import 'errors.dart';
import 'project_service.dart';
import 'storage.dart';

/// Receives files and hands them out to people entitled to see them.
class FileService {
  FileService(this.db, this.store, this.projects, this.storage);
  final ServerDatabase db;
  final EntityStore store;
  final ProjectService projects;
  final FileStorage storage;

  /// Stores a file under an identifier chosen by the device, so that a photo
  /// sent twice after a lost answer is kept once.
  Future<Json> receive(Caller caller, String projectId, String fileId,
      String name, Stream<List<int>> bytes) async {
    if (!isUuid(fileId))
      throw const ApiException.invalid('Identifiant invalide.');
    final access = await projects.accessOf(caller.id, projectId);
    if (!access.can(Permission.documentUpload) &&
        !access.can(Permission.photoAdd)) {
      throw const ApiException.forbidden();
    }
    final known = await _find(fileId);
    if (known != null) {
      if (known.uploadedBy != caller.id || known.projectId != projectId) {
        throw const ApiException.forbidden();
      }
      return known.toJson();
    }
    // Keep the last path segment and printable characters of the name.
    final clean = name
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[\x00-\x1f\x7f"]'), '')
        .trim();
    if (clean.isEmpty || clean.length > 200) {
      throw const ApiException.invalid('Nom de fichier invalide.');
    }
    final stored = await storage.write(fileId, clean, bytes);
    final row = FileRow(
      id: fileId,
      projectId: projectId,
      uploadedBy: caller.id,
      name: clean,
      mime: stored.mime,
      size: stored.size,
      sha256: stored.sha256,
      createdAt: store.clock().iso,
    );
    await db
        .into(db.storedFiles)
        .insert(row, onConflict: DoNothing(target: [db.storedFiles.id]));
    return row.toJson();
  }

  Future<FileRow?> _find(String id) =>
      (db.select(db.storedFiles)..where((f) => f.id.equals(id)))
          .getSingleOrNull();

  Future<(FileRow, File)> open(Caller caller, String fileId) async {
    if (!isUuid(fileId)) throw const ApiException.notFound();
    final row = await _find(fileId);
    if (row == null) throw const ApiException.notFound();
    final access = await projects.accessOf(caller.id, row.projectId);
    if (row.uploadedBy != caller.id && !await _isShared(access, fileId)) {
      throw const ApiException.notFound();
    }
    final file = storage.fileFor(fileId);
    if (!file.existsSync()) throw const ApiException.notFound();
    return (row, file);
  }

  /// A file is readable through a record that shows it, and only when that
  /// record itself is visible.
  Future<bool> _isShared(Access access, String fileId) async {
    for (final version in await store.children(
        EntityType.documentVersion, 'file_id', fileId)) {
      final document = await store.find(
          EntityType.document, version['documentId'] as String);
      return document != null && access.canSee(EntityType.document, document);
    }
    return (await store.children(EntityType.photo, 'file_id', fileId))
        .isNotEmpty;
  }
}
