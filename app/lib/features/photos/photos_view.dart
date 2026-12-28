import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';
import 'photo_parts.dart';

/// Every photo of a site, by day.
class PhotosView extends ConsumerWidget {
  const PhotosView({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = watchRecords(ref, EntityType.photo, projectId, Photo.new);
    if (photos == null) return const Loading();
    if (photos.isEmpty) {
      return ListView(padding: pagePadding(context), children: const [
        EmptyNote(
          icon: PhosphorIconsRegular.camera,
          title: 'Aucune photo',
          text: 'Prenez une photo avec le bouton Ajouter, même sans réseau. '
              'Elle partira dès le retour de la connexion.',
        ),
      ]);
    }
    photos.sort((a, b) => b.value.takenAt.compareTo(a.value.takenAt));
    final days = <DateTime, List<Held<Photo>>>{};
    for (final photo in photos) {
      days.putIfAbsent(dayOnly(photo.value.takenAt), () => []).add(photo);
    }
    final edge = pagePadding(context);
    return CustomScrollView(slivers: [
      for (final MapEntry(key: day, value: list) in days.entries) ...[
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: edge.left),
          sliver:
              SliverToBoxAdapter(child: SectionTitle(capitalise(longDay(day)))),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: edge.left),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 170,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8),
            itemCount: list.length,
            itemBuilder: (_, index) =>
                PhotoThumb(list[index], key: ValueKey(list[index].value.id)),
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 110)),
    ]);
  }
}
