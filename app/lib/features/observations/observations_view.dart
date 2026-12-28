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

IconData observationIcon(ObservationStatus status) => switch (status) {
      ObservationStatus.ouverte => PhosphorIconsFill.eye,
      ObservationStatus.enTraitement => PhosphorIconsFill.wrench,
      ObservationStatus.aVerifier => PhosphorIconsFill.sealQuestion,
      ObservationStatus.cloturee => PhosphorIconsFill.checkCircle,
    };

class ObservationTile extends ConsumerWidget {
  const ObservationTile(this.held, {super.key, this.siteName});
  final Held<Observation> held;
  final String? siteName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final item = held.value;
    final crew = ref.watch(crewProvider(item.projectId));
    return InkWell(
      onTap: () =>
          context.push('/chantier/${item.projectId}/observation/${item.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(observationIcon(item.status),
              size: 27, color: palette.observation(item.status).ink),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: Type.strong),
                const SizedBox(height: 4),
                Text(
                    [
                      if (siteName != null) siteName!,
                      crew.nameOf(item.createdBy),
                      shortDay(item.createdAt),
                      if (item.zone.isNotEmpty) item.zone,
                    ].join(' · '),
                    style: Type.small.copyWith(color: palette.inkSoft)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  ToneChip(item.status.label, palette.observation(item.status)),
                  ToneChip(
                      item.severity.label, palette.severity(item.severity)),
                  LocalStateMark(held.state),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

/// Open observations of a site first, closed ones on request.
class ObservationList extends ConsumerStatefulWidget {
  const ObservationList({super.key, required this.projectId});
  final String projectId;
  @override
  ConsumerState<ObservationList> createState() => _ObservationListState();
}

class _ObservationListState extends ConsumerState<ObservationList> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    final all = watchRecords(
        ref, EntityType.observation, widget.projectId, Observation.new);
    if (all == null) return const Loading();
    final shown = all
        .where((o) => (o.value.status == ObservationStatus.cloturee) == _closed)
        .toList()
      ..sort((a, b) => a.value.severity == b.value.severity
          ? b.value.createdAt.compareTo(a.value.createdAt)
          : b.value.severity.index - a.value.severity.index);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ChoiceBar<bool>(
        values: const [false, true],
        label: (closed) => closed ? 'Clôturées' : 'Ouvertes',
        selected: _closed,
        onSelected: (closed) => setState(() => _closed = closed),
      ),
      const SizedBox(height: 14),
      if (shown.isEmpty)
        Center(
          child: EmptyNote(
            icon: PhosphorIconsRegular.eye,
            title: _closed
                ? 'Aucune observation clôturée'
                : 'Aucune observation ouverte',
            text: 'Notez un constat avec le bouton Ajouter, même sans réseau, '
                'ou appuyez longuement sur un plan.',
          ),
        )
      else
        SheetList(children: [
          for (final held in shown)
            ObservationTile(held, key: ValueKey(held.value.id)),
        ]),
    ]);
  }
}
