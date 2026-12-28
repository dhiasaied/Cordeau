import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';
import '../../data/sync_engine.dart';
import '../documents/file_pick.dart';

/// Replaced in tests, where there is no camera.
final photoPickerProvider =
    Provider<Future<LocalFile?> Function(ImageSource source)>(
        (ref) => pickPhoto);

/// Camera or gallery, then a caption. Works without a connection.
Future<void> addPhoto(BuildContext context, WidgetRef ref, String projectId,
    {EntityType? parentType, String? parentId}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final (label, icon, source) in const [
            (
              'Prendre une photo',
              PhosphorIconsRegular.camera,
              ImageSource.camera
            ),
            (
              'Choisir dans la galerie',
              PhosphorIconsRegular.images,
              ImageSource.gallery
            ),
          ])
            ListTile(
              minTileHeight: 66,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              leading:
                  Icon(icon, size: 28, color: Palette.of(context).accentInk),
              title: Text(label, style: Type.strong),
              onTap: () => Navigator.pop(context, source),
            ),
        ]),
      ),
    ),
  );
  if (source == null || !context.mounted) return;
  LocalFile? file;
  final picked = await attempt(
      context, () async => file = await ref.read(photoPickerProvider)(source));
  if (!picked || file == null || !context.mounted) return;
  await open(
      context,
      PhotoForm(
          projectId: projectId,
          file: file!,
          parentType: parentType,
          parentId: parentId));
}

class PhotoForm extends ConsumerWidget {
  const PhotoForm(
      {super.key,
      required this.projectId,
      required this.file,
      this.parentType,
      this.parentId});
  final String projectId;
  final LocalFile file;
  final EntityType? parentType;
  final String? parentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RecordForm(
        title: 'Nouvelle photo',
        type: EntityType.photo,
        projectId: projectId,
        submitLabel: 'Ajouter la photo',
        header: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: Image.file(file.file,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  cacheWidth: 1200,
                  semanticLabel: 'Photo choisie'),
            ),
          ),
        ),
        lines: const [
          FormLine('caption', 'Légende', FormKind.paragraph,
              hint: 'Ferraillage avant coulage, file C'),
          FormLine('zone', 'Zone', FormKind.line),
        ],
        onSubmit: (values) => ref.read(syncEngineProvider).create(
            EntityType.photo,
            projectId,
            {
              ...values,
              'takenAt': ref.read(clockProvider)().toUtc().toIso8601String(),
              if (parentType != null) ...{
                'parentType': parentType!.name,
                'parentId': parentId,
              },
            },
            file: file),
      );
}

/// A photo as a square, fetched on first sight.
class PhotoThumb extends ConsumerWidget {
  const PhotoThumb(this.held, {super.key});
  final Held<Photo> held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final photo = held.value;
    final file = ref.watch(fileProvider(photo.fileId));
    return Semantics(
      button: true,
      image: true,
      label: photo.caption.isEmpty
          ? 'Photo du ${fullDay(photo.takenAt)}'
          : 'Photo : ${photo.caption}',
      excludeSemantics: true,
      child: Material(
        color: palette.raised,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context
              .push(recordRoute(photo.projectId, EntityType.photo, photo.id)),
          child: Stack(fit: StackFit.expand, children: [
            file.when(
              loading: () => const SizedBox(),
              error: (_, __) =>
                  Icon(PhosphorIconsRegular.cloudSlash, color: palette.inkSoft),
              data: (file) => PhotoImage(file,
                  tag: photo.id, fit: BoxFit.cover, cacheWidth: 480),
            ),
            if (held.state != LocalState.synced)
              Positioned(left: 6, bottom: 6, child: LocalStateMark(held.state)),
          ]),
        ),
      ),
    );
  }
}

class PhotoImage extends StatelessWidget {
  const PhotoImage(this.file,
      {super.key, required this.tag, required this.fit, this.cacheWidth});
  final File file;
  final String tag;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) => Hero(
        tag: 'photo$tag',
        child: Image.file(file,
            fit: fit,
            cacheWidth: cacheWidth,
            errorBuilder: (context, _, __) => Icon(
                PhosphorIconsRegular.imageBroken,
                color: Palette.of(context).inkSoft)),
      );
}

List<Held<Photo>> photosOf(WidgetRef ref, String projectId, String parentId) =>
    [
      for (final p
          in watchRecords(ref, EntityType.photo, projectId, Photo.new) ??
              const <Held<Photo>>[])
        if (p.value.parentId == parentId) p,
    ]..sort((a, b) => b.value.takenAt.compareTo(a.value.takenAt));

/// The photos of one record on one line, with the button that adds one.
class PhotoStrip extends ConsumerWidget {
  const PhotoStrip(
      {super.key,
      required this.projectId,
      required this.type,
      required this.id,
      this.size = 112});
  final String projectId;
  final EntityType type;
  final String id;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final photos = photosOf(ref, projectId, id);
    final canAdd =
        ref.watch(accessProvider(projectId))?.can(Permission.photoAdd) ?? false;
    if (photos.isEmpty && !canAdd) return const SizedBox.shrink();
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: photos.length + (canAdd ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (canAdd && index == 0) {
            return SizedBox(
              width: size,
              child: Semantics(
                button: true,
                label: 'Ajouter une photo',
                child: Material(
                  color: palette.accentWash,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => addPhoto(context, ref, projectId,
                        parentType: type, parentId: id),
                    child: Icon(PhosphorIconsRegular.cameraPlus,
                        size: 30, color: palette.accentInk),
                  ),
                ),
              ),
            );
          }
          final held = photos[index - (canAdd ? 1 : 0)];
          return SizedBox(
              width: size,
              child: PhotoThumb(held, key: ValueKey(held.value.id)));
        },
      ),
    );
  }
}
