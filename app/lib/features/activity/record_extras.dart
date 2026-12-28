import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../discussion/discussion.dart';
import '../photos/photo_parts.dart';
import 'history_page.dart';

/// What every record page ends with: photos, discussion and history.
List<Widget> recordExtras(EntityType type, Entity entity) => [
      if (photographable.contains(type)) ...[
        const SectionTitle('Photos'),
        PhotoStrip(projectId: entity.projectId, type: type, id: entity.id),
      ],
      if (discussable.contains(type)) ...[
        const SectionTitle('Discussion'),
        Discussion(projectId: entity.projectId, type: type, id: entity.id),
      ],
      const SizedBox(height: 26),
      Builder(
        builder: (context) => SheetList(children: [
          ListTile(
            minTileHeight: 60,
            leading: const Icon(PhosphorIconsRegular.clockCounterClockwise),
            title: const Text('Historique', style: Type.strong),
            trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
            onTap: () => open(context,
                HistoryPage(projectId: entity.projectId, entityId: entity.id)),
          ),
        ]),
      ),
    ];
