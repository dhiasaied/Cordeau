import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';
import 'site_form.dart';

/// The sites the person takes part in.
class SitesView extends ConsumerWidget {
  const SitesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sites = watchRecords(ref, EntityType.project, null, Project.new);
    final tasks =
        watchRecords(ref, EntityType.task, null, Task.new) ?? const [];
    if (sites == null) return const Loading();
    final sorted = sites.map((s) => s.value).toList()
      ..sort((a, b) => a.status == b.status
          ? a.name.compareTo(b.name)
          : a.status.index.compareTo(b.status.index));
    return ListView(
      padding:
          pagePadding(context, top: MediaQuery.paddingOf(context).top + 22),
      children: [
        const Text('Chantiers', style: Type.title),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => open(context, const SiteForm()),
              icon: const Icon(PhosphorIconsBold.plus),
              label: const Text('Ouvrir'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 56)),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const _JoinSheet(),
              ),
              icon: const Icon(PhosphorIconsRegular.ticket),
              label: const Text('Rejoindre'),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        if (sorted.isEmpty && awaitingFirstSync(ref))
          const Loading()
        else if (sorted.isEmpty)
          const EmptyNote(
            icon: PhosphorIconsRegular.barricade,
            title: 'Aucun chantier pour le moment',
            text:
                "Ouvrez un chantier si vous êtes maître d'ouvrage ou architecte, "
                "ou rejoignez-en un avec le code d'invitation reçu.",
          ),
        for (final (index, site) in sorted.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Arrive(
              index: index,
              child: _SiteCard(site, [
                for (final t in tasks)
                  if (t.value.projectId == site.id) t.value,
              ]),
            ),
          ),
      ],
    );
  }
}

class _SiteCard extends ConsumerWidget {
  const _SiteCard(this.site, this.tasks);
  final Project site;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final access = ref.watch(accessProvider(site.id));
    final now = today(ref);
    final late = tasks.where((t) => t.isLate(now)).length;
    final progress = overallProgress(tasks);
    return Sheet(
      onTap: () => context.push('/chantier/${site.id}'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(site.name, style: Type.title.copyWith(fontSize: 21))),
          const SizedBox(width: 12),
          Text(percent(progress),
              style:
                  Type.title.copyWith(fontSize: 21, color: palette.accentInk)),
        ]),
        const SizedBox(height: 4),
        Text(
            [
              if (access != null) access.role.label,
              if (site.address.isNotEmpty) site.address,
            ].join(' · '),
            style: Type.small.copyWith(color: palette.inkSoft)),
        const SizedBox(height: 8),
        Cord(progress: progress, height: 30),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(
            child: Text(
                site.endDate == null
                    ? site.status.label
                    : '${site.status.label}, fin prévue ${shortDay(site.endDate!)} ${site.endDate!.year}',
                style: Type.small.copyWith(color: palette.inkSoft)),
          ),
          if (late > 0)
            Text('${plural(late, 'tâche')} en retard',
                style: Type.label.copyWith(color: palette.red.ink)),
        ]),
      ]),
    );
  }
}

class _JoinSheet extends ConsumerStatefulWidget {
  const _JoinSheet();
  @override
  ConsumerState<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends ConsumerState<_JoinSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final engine = ref.read(syncEngineProvider);
    final navigator = Navigator.of(context);
    try {
      await engine.api.post('/v1/invitations/accept', {'code': _code.text});
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
      return;
    }
    await engine.sync();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(gutter + 6, 0, gutter + 6,
            24 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Rejoindre un chantier', style: Type.title),
            const SizedBox(height: 8),
            Text(
                "Saisissez le code transmis par la personne qui vous invite. "
                "Il est lié à votre adresse ${ref.watch(profileProvider).email}.",
                style: Type.body.copyWith(color: Palette.of(context).inkSoft)),
            const SizedBox(height: 18),
            TextField(
              controller: _code,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              style: Type.title.copyWith(letterSpacing: 3),
              decoration: InputDecoration(
                  labelText: "Code d'invitation", errorText: _error),
            ),
            const SizedBox(height: 18),
            ActionButton(label: 'Rejoindre le chantier', onPressed: _join),
          ],
        ),
      );
}
