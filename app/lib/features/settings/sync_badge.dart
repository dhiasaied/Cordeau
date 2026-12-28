import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/widgets/cord.dart';
import '../../data/local_database.dart';
import '../../data/providers.dart';
import 'outbox_page.dart';

/// A small permanent answer to "has my entry left the phone?".
class SyncBadge extends ConsumerWidget {
  const SyncBadge({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    final entries = ref.watch(outboxProvider).valueOrNull ?? const [];
    final problems =
        entries.where((e) => e.state != OutboxState.waiting).length;
    final (icon, text) = problems > 0
        ? (PhosphorIconsFill.warningCircle, 'À vérifier : $problems')
        : status.offline
            ? (PhosphorIconsRegular.cloudSlash, 'Hors ligne')
            : status.error != null
                ? (
                    PhosphorIconsRegular.cloudWarning,
                    'Synchronisation en échec'
                  )
                : entries.isNotEmpty
                    ? (PhosphorIconsRegular.cloudArrowUp, 'À envoyer')
                    : (PhosphorIconsRegular.cloudCheck, 'À jour');
    return IconButton(
      tooltip: text,
      color: color,
      onPressed: () => open(context, const OutboxPage()),
      icon: status.running && problems == 0
          ? CordLoader(width: 26, color: color)
          : Badge(
              isLabelVisible: entries.isNotEmpty,
              label: Text('${entries.length}'),
              child: Icon(icon, color: color),
            ),
    );
  }
}
