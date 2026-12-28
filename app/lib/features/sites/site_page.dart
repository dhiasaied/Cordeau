import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/widgets/cord_bar.dart';
import '../../data/providers.dart';
import '../documents/documents_view.dart';
import '../schedule/schedule_view.dart';
import '../settings/sync_badge.dart';
import '../tasks/tasks_view.dart';
import 'field_view.dart';
import 'quick_entry.dart';
import 'summary_view.dart';

/// One site, with its five working areas.
class SitePage extends ConsumerStatefulWidget {
  const SitePage({super.key, required this.id});
  final String id;
  @override
  ConsumerState<SitePage> createState() => _SitePageState();
}

class _SitePageState extends ConsumerState<SitePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final sites = watchRecords(ref, EntityType.project, null, Project.new);
    final site =
        sites?.where((s) => s.value.id == widget.id).firstOrNull?.value;
    if (site == null) return MissingPage(loading: sites == null);
    final access = ref.watch(accessProvider(site.id));
    void go(int tab) => setState(() => _tab = tab);
    return PopScope(
      // Back returns to the summary first, then leaves the site.
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) go(0);
      },
      child: Scaffold(
        appBar: _tab == 0
            ? null
            : AppBar(
                title: Text(const [
                  '',
                  'Tâches',
                  'Planning',
                  'Plans et documents',
                  'Terrain'
                ][_tab]),
                leading: BackButton(onPressed: () => go(0)),
                actions: const [SyncBadge()],
              ),
        body: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              0 => SummaryView(site: site, onTab: go),
              1 => TasksView(projectId: site.id),
              2 => ScheduleView(projectId: site.id),
              3 => DocumentsView(projectId: site.id),
              _ => FieldView(projectId: site.id),
            },
          ),
        ),
        floatingActionButton: access == null
            ? null
            : QuickEntryButton(projectId: site.id, access: access),
        bottomNavigationBar: CordBar(
          index: _tab,
          onSelected: go,
          items: const [
            BarItem('Synthèse', PhosphorIconsRegular.gauge,
                PhosphorIconsFill.gauge),
            BarItem('Tâches', PhosphorIconsRegular.listChecks,
                PhosphorIconsFill.listChecks),
            BarItem('Planning', PhosphorIconsRegular.calendarDots,
                PhosphorIconsFill.calendarDots),
            BarItem('Plans', PhosphorIconsRegular.blueprint,
                PhosphorIconsFill.blueprint),
            BarItem('Terrain', PhosphorIconsRegular.hardHat,
                PhosphorIconsFill.hardHat),
          ],
        ),
      ),
    );
  }
}
