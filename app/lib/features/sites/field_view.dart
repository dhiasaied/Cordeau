import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/parts.dart';
import '../journal/journal_parts.dart';
import '../meetings/meeting_parts.dart';
import '../observations/observations_view.dart';
import '../photos/photos_view.dart';
import '../visits/visit_parts.dart';

/// Everything written on site: observations, journal, photos, visits and
/// meetings.
class FieldView extends StatefulWidget {
  const FieldView({super.key, required this.projectId});
  final String projectId;
  @override
  State<FieldView> createState() => _FieldViewState();
}

class _FieldViewState extends State<FieldView> {
  EntityType _section = EntityType.observation;

  @override
  Widget build(BuildContext context) {
    final id = widget.projectId;
    final edge = pagePadding(context).left;
    return Column(children: [
      SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.fromLTRB(edge, 6, edge - 8, 8),
          child: ChoiceBar<EntityType>(
            scroll: true,
            values: const [
              EntityType.observation,
              EntityType.journalEntry,
              EntityType.photo,
              EntityType.visit,
              EntityType.meeting,
            ],
            label: (type) =>
                type == EntityType.journalEntry ? type.label : '${type.label}s',
            selected: _section,
            onSelected: (type) => setState(() => _section = type),
          ),
        ),
      ),
      Expanded(
        child: switch (_section) {
          EntityType.journalEntry => JournalView(projectId: id),
          EntityType.photo => PhotosView(projectId: id),
          EntityType.visit => VisitsView(projectId: id),
          EntityType.meeting => MeetingsView(projectId: id),
          _ => ListView(
              padding: pagePadding(context, bottom: 110),
              children: [ObservationList(projectId: id)]),
        },
      ),
    ]);
  }
}
