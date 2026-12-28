import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';
import '../activity/history_page.dart';
import '../discussion/discussion.dart';
import '../people/people_page.dart';
import '../reports/report_page.dart';
import '../settings/sync_badge.dart';
import 'site_form.dart';

/// Where the site stands, on one page.
class SummaryView extends ConsumerWidget {
  const SummaryView({super.key, required this.site, required this.onTab});
  final Project site;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(site.id));
    final crew = ref.watch(crewProvider(site.id));
    final tasks = [
      for (final t in watchRecords(ref, EntityType.task, site.id, Task.new) ??
          const <Held<Task>>[])
        t.value,
    ];
    List<T> all<T extends Entity>(EntityType type, T Function(Json) of) => [
          for (final r in watchRecords(ref, type, site.id, of) ?? <Held<T>>[])
            r.value,
        ];
    final now = today(ref);
    final late = tasks.where((t) => t.isLate(now)).length;
    final blocked = tasks.where((t) => t.status == TaskStatus.bloquee).length;
    final toValidate =
        tasks.where((t) => t.status == TaskStatus.aValider).length;
    final critical = all(EntityType.observation, Observation.new)
        .where((o) =>
            o.status != ObservationStatus.cloturee &&
            o.severity == Severity.critique)
        .length;
    final actions = all(EntityType.correctiveAction, CorrectiveAction.new)
        .where((a) => a.status != ActionStatus.validee)
        .length;
    final watched = [
      (late, 'tâche en retard', 'tâches en retard', 1, palette.red),
      (blocked, 'tâche bloquée', 'tâches bloquées', 1, palette.red),
      (toValidate, 'tâche à valider', 'tâches à valider', 1, palette.violet),
      (
        critical,
        'observation critique',
        'observations critiques',
        4,
        palette.red
      ),
      (
        actions,
        'action corrective en cours',
        'actions correctives en cours',
        4,
        palette.orange
      ),
    ].where((w) => w.$1 > 0).toList();
    final lots = progressByLot(tasks);
    return ListView(padding: EdgeInsets.zero, children: [
      SiteHeader(site: site, progress: overallProgress(tasks)),
      Padding(
        padding: pagePadding(context, top: 4, bottom: 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (watched.isNotEmpty) ...[
            const SectionTitle('À surveiller'),
            SheetList(children: [
              for (final (count, one, many, tab, tone) in watched)
                InkWell(
                  onTap: () => onTab(tab),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
                    child: Row(children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 44),
                        child: Text('$count',
                            style: Type.figure
                                .copyWith(fontSize: 27, color: tone.ink)),
                      ),
                      Expanded(
                          child: Text(count == 1 ? one : many,
                              style: Type.strong)),
                      const Icon(PhosphorIconsRegular.caretRight, size: 20),
                    ]),
                  ),
                ),
            ]),
          ],
          if (lots.isNotEmpty) ...[
            const SectionTitle("Avancement par corps d'état"),
            Sheet(
              child: Column(children: [
                for (final MapEntry(key: lot, value: share) in lots.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(children: [
                      Row(children: [
                        Expanded(
                            child: Text(lot.isEmpty ? "Sans corps d'état" : lot,
                                style: Type.strong.copyWith(fontSize: 15))),
                        Text(percent(share), style: Type.label),
                      ]),
                      Cord(progress: share, height: 22, thickness: 4),
                    ]),
                  ),
              ]),
            ),
          ],
          const SectionTitle('Le chantier'),
          SheetList(children: [
            ListTile(
              minTileHeight: 62,
              leading: const Icon(PhosphorIconsRegular.usersThree),
              title: const Text('Intervenants', style: Type.strong),
              subtitle: Text(plural(crew.active.length, 'personne')),
              trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
              onTap: () => open(context, PeoplePage(projectId: site.id)),
            ),
            ListTile(
              minTileHeight: 62,
              leading: const Icon(PhosphorIconsRegular.chatsCircle),
              title: const Text('Discussion', style: Type.strong),
              trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
              onTap: () => open(context, DiscussionPage(projectId: site.id)),
            ),
            ListTile(
              minTileHeight: 62,
              leading: const Icon(PhosphorIconsRegular.clockCounterClockwise),
              title: const Text('Historique', style: Type.strong),
              trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
              onTap: () => open(context, HistoryPage(projectId: site.id)),
            ),
            if (access?.can(Permission.reportGenerate) ?? false)
              ListTile(
                minTileHeight: 62,
                leading: const Icon(PhosphorIconsRegular.filePdf),
                title: const Text('Rapport PDF', style: Type.strong),
                trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
                onTap: () => open(context, ReportPage(site: site)),
              ),
            if (access?.can(Permission.projectEdit) ?? false)
              ListTile(
                minTileHeight: 62,
                leading: const Icon(PhosphorIconsRegular.pencilSimple),
                title: const Text('Fiche du chantier', style: Type.strong),
                trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
                onTap: () => open(context, SiteForm(site: site)),
              ),
          ]),
          if (site.description.isNotEmpty) ...[
            const SectionTitle('Description'),
            Text(site.description,
                style: Type.body.copyWith(color: palette.ink)),
          ],
        ]),
      ),
    ]);
  }
}

/// The site's name and its progress as one large cord, on the chosen colour.
class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key, required this.site, required this.progress});
  final Project site;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final on = palette.onAccent;
    return StatusBarOn(palette.accent,
        child: Container(
          color: palette.accent,
          padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 6, bottom: 22),
          child: Reading(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const SizedBox(width: 6),
                BackButton(color: on),
                const Spacer(),
                SyncBadge(color: on),
                const SizedBox(width: 6),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(gutter, 6, gutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Already large: past this size long words would be cut.
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.35,
                      child: Text(site.name,
                          style: Type.title.copyWith(color: on, fontSize: 28)),
                    ),
                    if (site.address.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(site.address, style: Type.small.copyWith(color: on)),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                        width: double.infinity,
                        child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 14,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: progress),
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 900),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, _) => Text(
                                    percent(value),
                                    textScaler: TextScaler.noScaling,
                                    style: Type.figure
                                        .copyWith(color: on, fontSize: 60)),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                    site.endDate == null
                                        ? site.status.label
                                        : '${site.status.label}\nFin prévue ${fullDay(site.endDate!)}',
                                    style: Type.small.copyWith(color: on)),
                              ),
                            ])),
                    const SizedBox(height: 8),
                    Cord(
                      progress: progress,
                      height: 40,
                      thickness: 8,
                      color: on,
                      track: mix(palette.accent, on, .45),
                      semanticLabel:
                          'Avancement du chantier ${percent(progress)}',
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ));
  }
}
