import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';
import '../activity/record_extras.dart';
import '../settings/outbox_page.dart';
import 'actions_section.dart';
import 'observation_form.dart';
import 'observations_view.dart';

class ObservationPage extends ConsumerWidget {
  const ObservationPage({super.key, required this.projectId, required this.id});
  final String projectId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        watchRecords(ref, EntityType.observation, projectId, Observation.new);
    final held = all?.where((o) => o.value.id == id).firstOrNull;
    if (held == null) return MissingPage(loading: all == null);
    final item = held.value;
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(projectId));
    final crew = ref.watch(crewProvider(projectId));
    final canEdit = access?.can(Permission.observationEdit, item.json) ?? false;
    final canClose =
        access?.can(Permission.observationClose, item.json) ?? false;
    final document = item.documentId == null
        ? null
        : watchRecords(ref, EntityType.document, projectId, SiteDocument.new)
            ?.where((d) => d.value.id == item.documentId)
            .firstOrNull
            ?.value;
    Future<void> move(ObservationStatus to) => ref
        .read(syncEngineProvider)
        .update(EntityType.observation, item.json, {'status': to.name});

    return Scaffold(
      appBar: AppBar(title: const Text('Observation'), actions: [
        if (canEdit)
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(PhosphorIconsRegular.pencilSimple),
            onPressed: () => open(context,
                ObservationForm(projectId: projectId, observation: item)),
          ),
      ]),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        if (held.state == LocalState.conflict) const ConflictNote(),
        Text(item.title, style: Type.title),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ToneChip(item.status.label, palette.observation(item.status),
              icon: observationIcon(item.status)),
          ToneChip(item.severity.label, palette.severity(item.severity)),
          LocalStateMark(held.state),
        ]),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(item.description, style: Type.body),
        ],
        const SizedBox(height: 18),
        SheetList(children: [
          Fact('Nature', item.category.label),
          Fact('Signalée par',
              '${crew.nameOf(item.createdBy)}, ${shortDay(item.createdAt)}'),
          Fact('À traiter par', crew.nameOf(item.assigneeId)),
          if (item.dueDate != null) Fact('Avant le', fullDay(item.dueDate!)),
          if (item.zone.isNotEmpty) Fact('Zone', item.zone),
          if (document != null)
            ListTile(
              minTileHeight: 60,
              leading: const Icon(PhosphorIconsRegular.mapPin),
              title: Text('Repérée sur ${document.title}',
                  style: Type.strong.copyWith(fontSize: 15)),
              trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
              onTap: () =>
                  context.push('/chantier/$projectId/document/${document.id}'),
            ),
        ]),
        const SizedBox(height: 16),
        if (canEdit && item.status == ObservationStatus.ouverte)
          _button('Prendre en charge', PhosphorIconsBold.wrench,
              () => move(ObservationStatus.enTraitement)),
        // With corrective actions, the status follows them.
        if (canEdit &&
            item.status == ObservationStatus.enTraitement &&
            actionsOf(ref, item).isEmpty)
          _button('Demander la vérification', PhosphorIconsBold.sealQuestion,
              () => move(ObservationStatus.aVerifier)),
        if (canClose && item.status == ObservationStatus.aVerifier)
          if (actionsOf(ref, item)
              .every((a) => a.status == ActionStatus.validee))
            _button("Clôturer l'observation", PhosphorIconsBold.check,
                () => move(ObservationStatus.cloturee))
          else
            Text('La clôture attend la validation de chaque action corrective.',
                style: Type.body.copyWith(color: palette.inkSoft)),
        if (canClose && item.status == ObservationStatus.cloturee)
          _button('Rouvrir', PhosphorIconsBold.arrowCounterClockwise,
              () => move(ObservationStatus.enTraitement),
              quiet: true),
        ActionsSection(observation: item),
        ...recordExtras(EntityType.observation, item),
      ]),
    );
  }

  Widget _button(String label, IconData icon, Future<void> Function() run,
          {bool quiet = false}) =>
      SizedBox(
          width: double.infinity,
          child: ActionButton(
              label: label, icon: icon, onPressed: run, quiet: quiet));
}
