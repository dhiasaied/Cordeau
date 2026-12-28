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
import '../../data/api_client.dart';
import '../../data/providers.dart';
import '../settings/outbox_page.dart';

/// Who did what, on a whole site or on one record. It is read from the
/// server, which alone knows the complete story.
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key, required this.projectId, this.entityId});
  final String projectId;
  final String? entityId;
  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _entries = <Json>[];
  bool _more = true;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final answer = await ref
          .read(apiProvider)
          .get('/v1/projects/${widget.projectId}/history', {
        if (widget.entityId != null) 'entityId': widget.entityId!,
        if (_entries.isNotEmpty) 'before': '${_entries.last['id']}',
      });
      final page = (answer['entries'] as List).cast<Json>();
      _entries.addAll(page);
      _more = page.isNotEmpty;
    } on Exception catch (error) {
      _error = error;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Historique')),
        body: _entries.isEmpty
            ? ListView(padding: pagePadding(context), children: [
                if (_busy)
                  const Loading()
                else if (_error != null)
                  EmptyNote(
                    icon: PhosphorIconsRegular.cloudSlash,
                    title: 'Historique indisponible',
                    text: failureText(_error!),
                    action: TextButton(
                        onPressed: _load, child: const Text('Réessayer')),
                  )
                else
                  const EmptyNote(
                    icon: PhosphorIconsRegular.clockCounterClockwise,
                    title: 'Aucune activité',
                    text:
                        "Les changements enregistrés par le serveur s'afficheront ici.",
                  ),
              ])
            : ListView.builder(
                padding: pagePadding(context),
                itemCount: _entries.length + 1,
                itemBuilder: (context, index) => index < _entries.length
                    ? _HistoryLine(_entries[index],
                        projectId: widget.projectId,
                        linked: widget.entityId == null)
                    : _more
                        ? Center(
                            child: ActionButton(
                                label: 'Afficher la suite',
                                quiet: true,
                                onPressed: _load))
                        : const SizedBox.shrink(),
              ),
      );
}

class _HistoryLine extends ConsumerWidget {
  const _HistoryLine(this.entry,
      {required this.projectId, required this.linked});
  final Json entry;
  final String projectId;
  final bool linked;

  static const _own = {
    EntityType.task,
    EntityType.intervention,
    EntityType.document,
    EntityType.observation,
    EntityType.journalEntry,
    EntityType.visit,
    EntityType.meeting,
    EntityType.photo,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final crew = ref.watch(crewProvider(projectId));
    final type =
        enumByName(EntityType.values, entry['entityType'], EntityType.project);
    final kind = entry['kind'] as String;
    final label = entry['label'] as String? ?? '';
    final changes = [
      if (kind == OperationKind.update.name)
        for (final MapEntry(:key, :value) in (entry['fields'] as Json).entries)
          if (entitySpecs[type]?[key] case final spec?
              when spec.type != FieldType.id || key == 'assigneeId')
            (key, (value as List).first, value.last, (spec.max ?? 0) > 200),
    ];
    final canOpen =
        linked && kind != OperationKind.delete.name && _own.contains(type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Sheet(
        padding: const EdgeInsets.all(14),
        onTap: canOpen
            ? () => context
                .push(recordRoute(projectId, type, entry['entityId'] as String))
            : null,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(
              switch (kind) {
                'create' => PhosphorIconsBold.plus,
                'delete' => PhosphorIconsBold.trash,
                _ => PhosphorIconsBold.pencilSimple,
              },
              size: 20,
              color: kind == 'delete' ? palette.red.ink : palette.accentInk),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.isEmpty ? type.label : label,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Type.strong),
                for (final (field, before, after, long) in changes)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                        long
                            ? '${fieldName(field)} : texte modifié'
                            : '${fieldName(field)} : '
                                '${valueText(type, field, before, crew)} → '
                                '${valueText(type, field, after, crew)}',
                        style: Type.body.copyWith(fontSize: 15)),
                  ),
                const SizedBox(height: 4),
                Text(
                    [
                      type.label,
                      switch (kind) {
                        'create' => 'ajout par ${entry['actorName']}',
                        'delete' => 'suppression par ${entry['actorName']}',
                        _ => 'modification par ${entry['actorName']}',
                      },
                      momentText(
                          DateTime.parse(entry['at'] as String).toLocal(),
                          ref.read(clockProvider)()),
                    ].join(' · '),
                    style: Type.small.copyWith(color: palette.inkSoft)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
