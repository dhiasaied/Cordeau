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
import '../../data/providers.dart';
import '../observations/observations_view.dart';
import '../settings/sync_badge.dart';
import '../tasks/task_parts.dart';

/// What waits for this person, across all their sites.
class TodayView extends ConsumerWidget {
  const TodayView({super.key, required this.onSites});
  final VoidCallback onSites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final me = ref.watch(profileProvider);
    final now = today(ref);
    final sites = watchRecords(ref, EntityType.project, null, Project.new);
    final tasks = watchRecords(ref, EntityType.task, null, Task.new);
    final interventions =
        watchRecords(ref, EntityType.intervention, null, Intervention.new);
    final observations =
        watchRecords(ref, EntityType.observation, null, Observation.new);
    final actions = watchRecords(
        ref, EntityType.correctiveAction, null, CorrectiveAction.new);
    if (sites == null ||
        tasks == null ||
        interventions == null ||
        observations == null ||
        actions == null) {
      return const Loading();
    }
    final names = {for (final s in sites) s.value.id: s.value.name};
    // With a single site, repeating its name would be noise.
    String? site(String id) => names.length > 1 ? names[id] : null;
    bool may(String projectId, Permission permission, Json target) =>
        ref.watch(accessProvider(projectId))?.can(permission, target) ?? false;

    final mine = tasks
        .where((t) =>
            t.value.assigneeId == me.id &&
            t.value.status != TaskStatus.terminee &&
            t.value.status != TaskStatus.aValider)
        .toList()
      ..sort((a, b) => (a.value.dueDate ?? DateTime(9999))
          .compareTo(b.value.dueDate ?? DateTime(9999)));
    final late = mine.where((t) => t.value.isLate(now)).toList();
    final soon = mine
        .where((t) =>
            !t.value.isLate(now) &&
            t.value.dueDate != null &&
            daysUntil(t.value.dueDate!, now) <= 7)
        .toList();
    final others =
        mine.where((t) => !late.contains(t) && !soon.contains(t)).toList();
    final toValidate = tasks
        .where((t) =>
            t.value.status == TaskStatus.aValider &&
            may(t.value.projectId, Permission.taskValidate, t.value.json))
        .toList();
    final toCheck = observations
        .where((o) => switch (o.value.status) {
              ObservationStatus.aVerifier => may(
                  o.value.projectId, Permission.observationClose, o.value.json),
              ObservationStatus.cloturee => false,
              _ => o.value.assigneeId == me.id,
            })
        .toList();
    final onSite = interventions
        .where((i) =>
            i.value.status != InterventionStatus.annulee &&
            !i.value.startDate.isAfter(now) &&
            !i.value.endDate.isBefore(now))
        .toList();
    final toAct = actions
        .map((a) => a.value)
        .where((a) => switch (a.status) {
              ActionStatus.validee => false,
              ActionStatus.realisee =>
                may(a.projectId, Permission.actionValidate, a.json),
              _ => a.assigneeId == me.id,
            })
        .toList();
    final total =
        mine.length + toValidate.length + toCheck.length + toAct.length;

    Widget taskSection(String title, List<Held<Task>> list) =>
        Column(children: [
          SectionTitle(title),
          SheetList(children: [
            for (final held in list)
              TaskRow(held,
                  key: ValueKey(held.value.id),
                  siteName: site(held.value.projectId)),
          ]),
        ]);

    final sections = [
      if (late.isNotEmpty) taskSection('En retard', late),
      if (toValidate.isNotEmpty) taskSection('À valider', toValidate),
      if (soon.isNotEmpty) taskSection('Cette semaine', soon),
      if (toCheck.isNotEmpty)
        Column(children: [
          const SectionTitle('Observations à suivre'),
          SheetList(children: [
            for (final held in toCheck)
              ObservationTile(held, siteName: site(held.value.projectId)),
          ]),
        ]),
      if (toAct.isNotEmpty)
        Column(children: [
          const SectionTitle('Actions correctives'),
          SheetList(children: [
            for (final action in toAct)
              ListTile(
                minTileHeight: 66,
                leading: Icon(PhosphorIconsRegular.wrench,
                    color: palette.action(action.status).ink),
                title: Text(action.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Type.strong),
                subtitle: Text([
                  if (site(action.projectId) case final name?) name,
                  action.status == ActionStatus.realisee
                      ? 'À valider'
                      : action.status.label,
                  if (action.dueDate != null) dueText(action.dueDate!, now),
                ].join(' · ')),
                onTap: () => context.push(recordRoute(action.projectId,
                    EntityType.observation, action.observationId)),
              ),
          ]),
        ]),
      if (onSite.isNotEmpty)
        Column(children: [
          const SectionTitle("Sur place aujourd'hui"),
          SheetList(children: [
            for (final held in onSite)
              ListTile(
                minTileHeight: 64,
                leading: Icon(PhosphorIconsRegular.hardHat,
                    color: palette.intervention(held.value.status).ink),
                title: Text(held.value.title, style: Type.strong),
                subtitle: Text([
                  if (site(held.value.projectId) case final name?) name,
                  ref
                      .watch(crewProvider(held.value.projectId))
                      .nameOf(held.value.assigneeId),
                ].join(' · ')),
                onTap: () => context.push(
                    '/chantier/${held.value.projectId}/intervention/${held.value.id}'),
              ),
          ]),
        ]),
      if (others.isNotEmpty) taskSection('Plus tard', others),
    ];

    final waiting = awaitingFirstSync(ref);
    return ListView(padding: EdgeInsets.zero, children: [
      StatusBarOn(palette.accent,
          child: Container(
            color: palette.accent,
            padding: EdgeInsets.fromLTRB(
                0, MediaQuery.paddingOf(context).top + 18, 0, 26),
            child: Reading(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(capitalise(longDay(now)),
                            style: Type.section.copyWith(
                                color: palette.onAccent, fontSize: 16)),
                      ),
                      SyncBadge(color: palette.onAccent),
                    ]),
                    const SizedBox(height: 14),
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.35,
                      child: Text(
                          sites.isEmpty && waiting
                              ? 'Vos chantiers arrivent'
                              : total == 0
                                  ? 'Rien ne vous attend'
                                  : total == 1
                                      ? 'Un point vous attend'
                                      : '$total points vous attendent',
                          style: Type.figure.copyWith(
                              color: palette.onAccent,
                              fontSize: 34,
                              height: 1.08)),
                    ),
                    if (late.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('dont ${plural(late.length, 'tâche')} en retard',
                          style:
                              Type.section.copyWith(color: palette.onAccent)),
                    ],
                  ],
                ),
              ),
            ),
          )),
      Padding(
        padding: pagePadding(context, top: 0),
        child: Column(children: [
          if (sites.isEmpty && waiting)
            const Loading()
          else if (sites.isEmpty)
            EmptyNote(
              icon: PhosphorIconsRegular.barricade,
              title: 'Bienvenue sur Cordeau',
              text:
                  'Ouvrez votre premier chantier ou rejoignez celui où vous êtes invité.',
              action: FilledButton(
                  onPressed: onSites, child: const Text('Voir les chantiers')),
            )
          else if (sections.isEmpty)
            const EmptyNote(
              icon: PhosphorIconsRegular.checkCircle,
              title: 'Vous êtes à jour',
              text:
                  'Vos tâches, validations et observations apparaîtront ici dès qu\'il y en aura.',
            ),
          for (final (index, section) in sections.indexed)
            Arrive(index: index, child: section),
        ]),
      ),
    ]);
  }
}
