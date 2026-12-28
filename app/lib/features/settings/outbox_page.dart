import 'dart:convert';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';

/// Shown on a record two people changed at the same time.
class ConflictNote extends StatelessWidget {
  const ConflictNote({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Sheet(
        color: palette.red.wash,
        onTap: () => open(context, const OutboxPage()),
        child: Row(children: [
          Icon(PhosphorIconsBold.gitFork, color: palette.red.ink),
          const SizedBox(width: 12),
          Expanded(
              child: Text(
                  "Quelqu'un a modifié la même information. Choisissez la version à garder.",
                  style: Type.strong
                      .copyWith(color: palette.red.ink, fontSize: 15))),
          Icon(PhosphorIconsRegular.caretRight, color: palette.red.ink),
        ]),
      ),
    );
  }
}

const _fieldNames = {
  'status': 'Statut',
  'progress': 'Avancement',
  'blockedReason': 'Blocage',
  'title': 'Titre',
  'description': 'Détails',
  'zone': 'Zone',
  'category': 'Nature',
  'severity': 'Gravité',
  'assigneeId': 'À traiter par',
  'dueDate': 'Échéance',
  'date': 'Date',
  'weather': 'Météo',
  'temperature': 'Température',
  'workforce': 'Effectif',
  'workDone': 'Travaux réalisés',
  'deliveries': 'Livraisons',
  'incidents': 'Incidents',
  'caption': 'Légende',
  'lot': "Corps d'état",
  'priority': 'Priorité',
  'startDate': 'Début',
  'endDate': 'Fin',
  'visa': 'Visa',
  'visaNote': 'Motif du visa',
  'name': 'Nom',
  'address': 'Adresse',
  'reference': 'Référence',
  'role': 'Rôle',
  'note': 'Précisions',
  'fileId': 'Fichier',
  'versionNumber': 'Version',
  'resultNote': 'Compte rendu',
  'purpose': 'Objet',
  'subject': 'Objet',
  'attendees': 'Présents',
  'findings': 'Constats',
  'minutes': 'Compte rendu',
  'decisions': 'Décisions',
  'nextDate': 'Prochaine réunion',
  'body': 'Message',
};

String fieldName(String field) => _fieldNames[field] ?? field;

/// A stored value as a person would say it.
String valueText(EntityType type, String field, Object? value, Crew crew) {
  if (value == null || value == '') return 'vide';
  final spec = entitySpecs[type]?[field];
  return switch (spec?.type) {
    FieldType.choice =>
      (spec!.choices.where((c) => c.name == value).firstOrNull as Labelled?)
              ?.label ??
          '$value',
    FieldType.day => fullDay(DateTime.parse(value as String)),
    FieldType.id when field == 'assigneeId' => crew.nameOf(value as String),
    _ when field == 'progress' => '$value %',
    _ => '$value',
  };
}

/// What has not reached the server yet, and what needs a decision.
class OutboxPage extends ConsumerWidget {
  const OutboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    final entries = ref.watch(outboxProvider).valueOrNull ?? const [];
    final palette = Palette.of(context);
    final now = ref.read(clockProvider)();
    List<OutboxEntry> of(OutboxState state) =>
        entries.where((e) => e.state == state).toList();
    final conflicts = of(OutboxState.conflict);
    final rejected = of(OutboxState.rejected);
    final waiting = of(OutboxState.waiting);
    return Scaffold(
      appBar: AppBar(title: const Text('Synchronisation')),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(
            status.offline
                ? 'Hors ligne'
                : status.error != null
                    ? 'Synchronisation interrompue'
                    : entries.isEmpty
                        ? 'Tout est à jour'
                        : 'Synchronisation en cours',
            style: Type.title),
        const SizedBox(height: 6),
        Text(
            status.error ??
                (status.lastSuccess == null
                    ? 'Aucun échange depuis le démarrage.'
                    : 'Dernier échange : ${momentText(status.lastSuccess!, now).toLowerCase()}.'),
            style: Type.body.copyWith(color: palette.inkSoft)),
        const SizedBox(height: 16),
        ActionButton(
            label: 'Synchroniser maintenant',
            icon: PhosphorIconsBold.arrowsClockwise,
            quiet: true,
            onPressed: ref.read(syncEngineProvider).sync),
        if (conflicts.isNotEmpty) ...[
          const SectionTitle('À départager'),
          for (final entry in conflicts) _Conflict(entry),
        ],
        if (rejected.isNotEmpty) ...[
          const SectionTitle('Refusé par le serveur'),
          for (final entry in rejected) _Rejected(entry),
        ],
        if (waiting.isNotEmpty) ...[
          const SectionTitle('En attente d\'envoi'),
          SheetList(children: [
            for (final entry in waiting)
              ListTile(
                minTileHeight: 62,
                leading: const Icon(PhosphorIconsRegular.cloudArrowUp),
                title: Text(_headline(entry), style: Type.strong),
                subtitle: Text(
                    momentText(DateTime.parse(entry.createdAt).toLocal(), now)),
              ),
          ]),
        ],
      ]),
    );
  }
}

String _headline(OutboxEntry entry) {
  final type = EntityType.values.byName(entry.type);
  final data = jsonDecode(entry.data) as Json;
  final text =
      (data['title'] ?? data['caption'] ?? data['workDone'] ?? '') as String;
  if (text.isNotEmpty) return '${type.label} : $text';
  return entry.kind == OperationKind.create.name
      ? type.label
      : '${type.label} : ${data.keys.map((k) => fieldName(k).toLowerCase()).join(', ')}';
}

final _recordProvider = FutureProvider.autoDispose
    .family<LocalRecord?, (String, String)>((ref, key) {
  // Read again whenever the queue moves.
  ref.watch(outboxProvider);
  final db = ref.watch(syncEngineProvider).db;
  return (db.select(db.records)
        ..where((r) => r.type.equals(key.$1) & r.id.equals(key.$2)))
      .getSingleOrNull();
});

/// Both versions side by side, and one choice.
class _Conflict extends ConsumerWidget {
  const _Conflict(this.entry);
  final OutboxEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final engine = ref.read(syncEngineProvider);
    final record =
        ref.watch(_recordProvider((entry.type, entry.entityId))).valueOrNull;
    final theirs = record?.base == null
        ? const <String, dynamic>{}
        : jsonDecode(record!.base!) as Json;
    final mine = jsonDecode(entry.data) as Json;
    final type = EntityType.values.byName(entry.type);
    final crew = ref.watch(crewProvider(entry.projectId));
    final fields =
        (jsonDecode(entry.conflictingFields ?? '[]') as List).cast<String>();
    Widget version(String title, Json from) => Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Type.label.copyWith(color: palette.inkSoft)),
            const SizedBox(height: 4),
            for (final field in fields)
              Text(valueText(type, field, from[field], crew),
                  style: Type.strong),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Sheet(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((theirs['title'] ?? theirs['caption'] ?? type.label) as String,
              style: Type.section),
          const SizedBox(height: 4),
          Text(fields.map(fieldName).join(', '),
              style: Type.small.copyWith(color: palette.inkSoft)),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            version('Votre saisie', mine),
            const SizedBox(width: 14),
            version('Sur le serveur', theirs),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
                label: 'Garder ma saisie',
                onPressed: () => engine.keepMine(entry)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
                label: 'Garder celle du serveur',
                quiet: true,
                onPressed: () => engine.discard(entry)),
          ),
        ]),
      ),
    );
  }
}

class _Rejected extends ConsumerWidget {
  const _Rejected(this.entry);
  final OutboxEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final engine = ref.read(syncEngineProvider);
    final crew = ref.watch(crewProvider(entry.projectId));
    final type = EntityType.values.byName(entry.type);
    final data = jsonDecode(entry.data) as Json;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Sheet(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_headline(entry), style: Type.section),
          const SizedBox(height: 6),
          Text(entry.message ?? 'Demande refusée.',
              style: Type.body.copyWith(color: palette.red.ink)),
          const SizedBox(height: 8),
          // The text stays readable, so nothing typed on site is lost.
          for (final MapEntry(:key, :value) in data.entries)
            if (value is String && value.length > 40)
              SelectableText(
                  '${fieldName(key)} : ${valueText(type, key, value, crew)}',
                  style: Type.small),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            TextButton(
                onPressed: () => attempt(context, () => engine.retry(entry)),
                child: const Text('Renvoyer')),
            TextButton(
              onPressed: () async {
                if (await confirm(context,
                        title: 'Abandonner cette saisie ?',
                        text: 'Elle sera effacée de cet appareil.',
                        action: 'Abandonner',
                        danger: true) &&
                    context.mounted) {
                  await attempt(context, () => engine.discard(entry));
                }
              },
              child: const Text('Abandonner'),
            ),
          ]),
        ]),
      ),
    );
  }
}
