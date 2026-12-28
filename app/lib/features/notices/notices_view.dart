import 'dart:async';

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

class NoticesView extends ConsumerWidget {
  const NoticesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesProvider).valueOrNull;
    if (notices == null) return const Loading();
    final palette = Palette.of(context);
    final now = ref.read(clockProvider)();
    final engine = ref.read(syncEngineProvider);
    final unread = notices.any((n) => n.readAt == null);
    return ListView(
      padding:
          pagePadding(context, top: MediaQuery.paddingOf(context).top + 22),
      children: [
        Row(children: [
          const Expanded(child: Text('Notifications', style: Type.title)),
          if (unread)
            TextButton(
                onPressed: () => attempt(context, engine.markRead),
                child: const Text('Tout lire')),
        ]),
        const SizedBox(height: 14),
        if (notices.isEmpty)
          const EmptyNote(
            icon: PhosphorIconsRegular.bell,
            title: 'Rien de nouveau',
            text:
                'Les tâches confiées, validations, échéances et nouveaux documents '
                'vous seront signalés ici.',
          )
        else
          SheetList(children: [
            for (final notice in notices)
              InkWell(
                onTap: () {
                  if (notice.readAt == null) {
                    unawaited(
                        attempt(context, () => engine.markRead(notice.id)));
                  }
                  context.push(recordRoute(
                      notice.projectId,
                      enumByName(EntityType.values, notice.entityType,
                          EntityType.project),
                      notice.entityId));
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 14, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        label: notice.readAt == null ? 'Non lue' : null,
                        child: Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.only(top: 6, right: 11),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: notice.readAt == null
                                  ? palette.accentInk
                                  : Colors.transparent),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notice.title,
                                style: Type.strong.copyWith(
                                    fontWeight: notice.readAt == null
                                        ? FontWeight.w700
                                        : FontWeight.w500)),
                            const SizedBox(height: 2),
                            Text(notice.body,
                                style: Type.body.copyWith(fontSize: 15)),
                            const SizedBox(height: 4),
                            Text(
                                momentText(
                                    DateTime.parse(notice.createdAt).toLocal(),
                                    now),
                                style: Type.small
                                    .copyWith(color: palette.inkSoft)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ]),
      ],
    );
  }
}
