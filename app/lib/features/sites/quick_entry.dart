import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../documents/document_form.dart';
import '../journal/journal_parts.dart';
import '../meetings/meeting_parts.dart';
import '../observations/observation_form.dart';
import '../photos/photo_parts.dart';
import '../schedule/intervention_form.dart';
import '../tasks/task_form.dart';
import '../visits/visit_parts.dart';

class _Entry {
  const _Entry(this.label, this.icon, this.permission, this.page);
  final String label;
  final IconData icon;
  final Permission permission;

  /// Null for a photo, which starts with the camera instead of a form.
  final Widget Function(String projectId)? page;
}

/// What can be written on site, most urgent first.
final _entries = [
  _Entry('Observation', PhosphorIconsRegular.eye, Permission.observationCreate,
      (id) => ObservationForm(projectId: id)),
  const _Entry('Photo', PhosphorIconsRegular.camera, Permission.photoAdd, null),
  _Entry('Page du journal', PhosphorIconsRegular.notebook,
      Permission.journalWrite, (id) => JournalForm(projectId: id)),
  _Entry('Tâche', PhosphorIconsRegular.listPlus, Permission.taskCreate,
      (id) => TaskForm(projectId: id)),
  _Entry('Intervention', PhosphorIconsRegular.calendarPlus,
      Permission.scheduleManage, (id) => InterventionForm(projectId: id)),
  _Entry('Plan ou document', PhosphorIconsRegular.filePlus,
      Permission.documentUpload, (id) => DocumentForm(projectId: id)),
  _Entry('Visite', PhosphorIconsRegular.footprints, Permission.visitManage,
      (id) => VisitForm(projectId: id)),
  _Entry('Compte rendu de réunion', PhosphorIconsRegular.usersFour,
      Permission.meetingManage, (id) => MeetingForm(projectId: id)),
];

/// One button, always at the same place, for everything that can be added.
class QuickEntryButton extends ConsumerWidget {
  const QuickEntryButton(
      {super.key, required this.projectId, required this.access});
  final String projectId;
  final Access access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    return FloatingActionButton.extended(
      heroTag: null,
      backgroundColor: palette.accent,
      foregroundColor: palette.onAccent,
      elevation: 3,
      extendedTextStyle: Type.strong.copyWith(fontFamily: 'Archivo'),
      icon: const Icon(PhosphorIconsBold.plus),
      label: const Text('Ajouter'),
      onPressed: () async {
        final entry = await showModalBottomSheet<_Entry>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final entry in _entries)
                  if (access.can(entry.permission))
                    ListTile(
                      minTileHeight: 66,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      leading:
                          Icon(entry.icon, size: 28, color: palette.accentInk),
                      title: Text(entry.label, style: Type.strong),
                      onTap: () => Navigator.pop(context, entry),
                    ),
              ]),
            ),
          ),
        );
        if (entry == null || !context.mounted) return;
        if (entry.page case final page?) {
          await open(context, page(projectId));
        } else {
          await addPhoto(context, ref, projectId);
        }
      },
    );
  }
}
