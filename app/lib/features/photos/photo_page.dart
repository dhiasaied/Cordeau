import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../core/widgets/record_form.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';
import 'photo_parts.dart';

class PhotoPage extends ConsumerWidget {
  const PhotoPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = watchRecords(ref, EntityType.photo, projectId, Photo.new);
    final held = all?.where((p) => p.value.id == id).firstOrNull;
    if (held == null) return MissingPage(loading: all == null);
    final photo = held.value;
    final canEdit = ref
            .watch(accessProvider(projectId))
            ?.can(Permission.photoEdit, photo.json) ??
        false;
    final parent =
        EntityType.values.where((t) => t.name == photo.parentType).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Photo'), actions: [
        if (canEdit) ...[
          IconButton(
            tooltip: 'Modifier la légende',
            icon: const Icon(PhosphorIconsRegular.pencilSimple),
            onPressed: () => open(
                context,
                RecordForm(
                  title: 'Légende',
                  type: EntityType.photo,
                  initial: photo.json,
                  submitLabel: 'Enregistrer',
                  lines: const [
                    FormLine('caption', 'Légende', FormKind.paragraph),
                    FormLine('zone', 'Zone', FormKind.line),
                  ],
                  onSubmit: (values) => ref
                      .read(syncEngineProvider)
                      .update(EntityType.photo, photo.json, values),
                )),
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(PhosphorIconsRegular.trash),
            onPressed: () => deleteRecord(context, ref, EntityType.photo, photo,
                'Supprimer cette photo ?'),
          ),
        ],
      ]),
      body: Column(children: [
        Expanded(
          child: ref.watch(fileProvider(photo.fileId)).when(
                loading: () => const Loading(),
                error: (error, _) => Center(
                  child: EmptyNote(
                    icon: PhosphorIconsRegular.cloudSlash,
                    title: 'Photo indisponible',
                    text: error is OfflineFailure
                        ? "Elle n'a pas encore été ouverte sur cet appareil. Connectez-vous pour la recevoir."
                        : failureText(error),
                    action: TextButton(
                        onPressed: () =>
                            ref.invalidate(fileProvider(photo.fileId)),
                        child: const Text('Réessayer')),
                  ),
                ),
                data: (file) => InteractiveViewer(
                  maxScale: 6,
                  child: Center(
                      child:
                          PhotoImage(file, tag: photo.id, fit: BoxFit.contain)),
                ),
              ),
        ),
        SafeArea(
          top: false,
          child: Reading(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (photo.caption.isNotEmpty)
                    Text(photo.caption, style: Type.strong),
                  const SizedBox(height: 4),
                  Text(
                      [
                        ref
                            .watch(crewProvider(projectId))
                            .nameOf(photo.createdBy),
                        '${fullDay(photo.takenAt)} à ${hourOf(photo.takenAt)}',
                        if (photo.zone.isNotEmpty) photo.zone,
                      ].join(' · '),
                      style: Type.small),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: LocalStateMark(held.state)),
                  if (parent != null && parent != EntityType.correctiveAction)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(PhosphorIconsRegular.link),
                        label: Text('Voir : ${parent.label.toLowerCase()}'),
                        onPressed: () => context.push(
                            recordRoute(projectId, parent, photo.parentId!)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
