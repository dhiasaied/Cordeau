import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'errors.dart';
import 'passwords.dart';

class StoredBytes {
  const StoredBytes(this.size, this.sha256, this.mime);
  final int size;
  final String sha256;
  final String mime;
}

/// Accepted extensions and the type each one is served with.
const acceptedTypes = {
  '.pdf': 'application/pdf',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.dwg': 'image/vnd.dwg',
  '.dxf': 'image/vnd.dxf',
  '.docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  '.xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
};

/// Keeps plans, documents and photos as plain files. Paths come from
/// generated identifiers only, never from a name somebody typed.
class FileStorage {
  FileStorage(this.root, {required this.maxBytes});
  final Directory root;
  final int maxBytes;

  File fileFor(String id) => File(p.join(root.path, id.substring(0, 2), id));

  /// Writes [bytes] next to their final place, checks size and content, and
  /// only then moves them there.
  Future<StoredBytes> write(
      String id, String name, Stream<List<int>> bytes) async {
    final mime = acceptedTypes[p.extension(name).toLowerCase()];
    if (mime == null) {
      throw const ApiException.invalid(
          'Format non accepté. Formats possibles : PDF, PNG, JPEG, WebP, DWG, DXF, DOCX, XLSX.');
    }
    final target = fileFor(id);
    await target.parent.create(recursive: true);
    final draft =
        File('${target.path}.${hashToken(newToken()).substring(0, 8)}.part');
    final sink = draft.openWrite();
    final digest = _DigestSink();
    final hasher = sha256.startChunkedConversion(digest);
    final head = <int>[];
    var size = 0;
    try {
      await for (final chunk in bytes) {
        size += chunk.length;
        if (size > maxBytes) {
          throw ApiException(413, 'too_large',
              'Fichier trop lourd : ${maxBytes ~/ (1024 * 1024)} Mo au maximum.');
        }
        if (head.length < 1024) head.addAll(chunk.take(1024 - head.length));
        hasher.add(chunk);
        sink.add(chunk);
        await sink.flush();
      }
      await sink.close();
      hasher.close();
      if (size == 0) throw const ApiException.invalid('Le fichier est vide.');
      if (!_looksLike(mime, head)) {
        throw const ApiException.invalid(
            'Le contenu du fichier ne correspond pas à son extension.');
      }
      await draft.rename(target.path);
      return StoredBytes(size, digest.value.toString(), mime);
    } catch (_) {
      await sink.close().catchError((_) {});
      if (draft.existsSync()) await draft.delete();
      rethrow;
    }
  }

  static bool _looksLike(String mime, List<int> head) {
    bool starts(List<int> signature, [int offset = 0]) {
      if (head.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (head[offset + i] != signature[i]) return false;
      }
      return true;
    }

    return switch (mime) {
      'application/pdf' => starts(ascii.encode('%PDF-')),
      'image/png' => starts([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      'image/jpeg' => starts([0xFF, 0xD8, 0xFF]),
      'image/webp' =>
        starts(ascii.encode('RIFF')) && starts(ascii.encode('WEBP'), 8),
      'image/vnd.dwg' => starts(ascii.encode('AC10')),
      'image/vnd.dxf' => !head.contains(0) &&
          latin1.decode(head).toUpperCase().contains('SECTION'),
      _ => starts([0x50, 0x4B, 0x03, 0x04]),
    };
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}
