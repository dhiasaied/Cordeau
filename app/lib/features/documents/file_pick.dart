import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/api_client.dart';
import '../../data/sync_engine.dart';

const _maxBytes = 40 * 1024 * 1024;

/// Lets the person choose a plan or a document; null when they cancel.
Future<LocalFile?> pickDocument() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const [
      'pdf', 'png', 'jpg', 'jpeg', 'webp', 'dwg', 'dxf', 'docx', 'xlsx', //
    ],
  );
  final picked = result?.files.singleOrNull;
  if (picked == null || picked.path == null) return null;
  final file = File(picked.path!);
  if (await file.length() > _maxBytes) {
    throw const ApiFailure(413, 'Fichier trop lourd : 40 Mo au maximum.');
  }
  return LocalFile(file, picked.name);
}

/// Takes or chooses a photo, reduced so that it can leave over a weak
/// network and still show the detail.
Future<LocalFile?> pickPhoto(ImageSource source) async {
  final photo = await ImagePicker().pickImage(
      source: source, maxWidth: 2048, maxHeight: 2048, imageQuality: 84);
  if (photo == null) return null;
  return LocalFile(File(photo.path), photo.name);
}

bool isPicture(String name) =>
    RegExp(r'\.(png|jpe?g|webp)$', caseSensitive: false).hasMatch(name);
