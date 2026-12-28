import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/providers.dart';
import 'widgets/parts.dart';

/// Opens a page that has no address of its own, such as a form.
Future<T?> open<T>(BuildContext context, Widget page) =>
    Navigator.of(context, rootNavigator: true)
        .push<T>(MaterialPageRoute(builder: (_) => page));

/// The address of a record; kinds without a page lead to their site.
String recordRoute(String projectId, EntityType type, String id) {
  final page = switch (type) {
    EntityType.task => 'tache',
    EntityType.intervention => 'intervention',
    EntityType.document => 'document',
    EntityType.observation => 'observation',
    EntityType.journalEntry => 'journal',
    EntityType.visit => 'visite',
    EntityType.meeting => 'reunion',
    EntityType.photo => 'photo',
    _ => null,
  };
  return page == null
      ? '/chantier/$projectId'
      : '/chantier/$projectId/$page/$id';
}

/// Shown while a record loads, or once it no longer exists here.
class MissingPage extends StatelessWidget {
  const MissingPage({super.key, required this.loading});
  final bool loading;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: loading
            ? const Loading()
            : const EmptyNote(
                icon: PhosphorIconsRegular.linkBreak,
                title: 'Élément introuvable',
                text: "Il a été supprimé, ou vous n'y avez plus accès.",
              ),
      );
}

Future<void> deleteRecord(BuildContext context, WidgetRef ref, EntityType type,
    Entity entity, String question) async {
  if (!await confirm(context,
          title: question,
          text: "Il disparaîtra pour tous les intervenants. "
              "L'historique garde la trace de la suppression.",
          action: 'Supprimer',
          danger: true) ||
      !context.mounted) {
    return;
  }
  final navigator = Navigator.of(context);
  if (await attempt(
      context, () => ref.read(syncEngineProvider).delete(type, entity.json))) {
    navigator.pop();
  }
}
