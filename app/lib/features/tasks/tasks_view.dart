import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/widgets/parts.dart';
import '../../data/providers.dart';
import 'task_parts.dart';

enum _Filter {
  open('Ouvertes'),
  mine('Les miennes'),
  toValidate('À valider'),
  late('En retard'),
  done('Terminées');

  const _Filter(this.label);
  final String label;
}

/// All tasks of a site, grouped by trade.
class TasksView extends ConsumerStatefulWidget {
  const TasksView({super.key, required this.projectId});
  final String projectId;
  @override
  ConsumerState<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends ConsumerState<TasksView> {
  _Filter? _chosen;

  @override
  Widget build(BuildContext context) {
    final tasks =
        watchRecords(ref, EntityType.task, widget.projectId, Task.new);
    if (tasks == null) return const Loading();
    final access = ref.watch(accessProvider(widget.projectId));
    final now = today(ref);
    // People who carry out work first want their own list.
    final filter = _chosen ??
        (access?.can(Permission.taskCreate) ?? true
            ? _Filter.open
            : _Filter.mine);
    bool keep(Task task) => switch (filter) {
          _Filter.open => task.status != TaskStatus.terminee,
          _Filter.mine => task.assigneeId == access?.userId &&
              task.status != TaskStatus.terminee,
          _Filter.toValidate => task.status == TaskStatus.aValider,
          _Filter.late => task.isLate(now),
          _Filter.done => task.status == TaskStatus.terminee,
        };
    final groups = <String, List<Held<Task>>>{};
    for (final held in tasks.where((t) => keep(t.value))) {
      groups.putIfAbsent(held.value.lot.trim(), () => []).add(held);
    }
    final names = groups.keys.toList()
      ..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
    for (final group in groups.values) {
      group.sort((a, b) => _byUrgency(a.value, b.value));
    }
    return ListView(
      padding: pagePadding(context, bottom: 110),
      children: [
        ChoiceBar<_Filter>(
          values: _Filter.values,
          label: (f) => f.label,
          selected: filter,
          onSelected: (f) => setState(() => _chosen = f),
          scroll: true,
        ),
        if (names.isEmpty)
          EmptyNote(
            icon: PhosphorIconsRegular.listChecks,
            title: tasks.isEmpty ? 'Aucune tâche' : 'Rien dans cette liste',
            text: tasks.isEmpty
                ? 'Les tâches du chantier apparaîtront ici, classées par corps d\'état.'
                : 'Choisissez un autre filtre pour voir les autres tâches.',
          ),
        for (final (index, name) in names.indexed)
          Arrive(
            key: ValueKey('$filter$name'),
            index: index,
            child: Column(children: [
              SectionTitle(name.isEmpty ? 'Sans corps d\'état' : name),
              SheetList(children: [
                for (final held in groups[name]!)
                  TaskRow(held, key: ValueKey(held.value.id)),
              ]),
            ]),
          ),
      ],
    );
  }
}

/// Dated work first, the nearest date before; then by priority.
int _byUrgency(Task a, Task b) {
  final (x, y) = (a.dueDate, b.dueDate);
  if (x != null && y != null && x != y) return x.compareTo(y);
  if ((x == null) != (y == null)) return x == null ? 1 : -1;
  return b.priority.index - a.priority.index;
}
