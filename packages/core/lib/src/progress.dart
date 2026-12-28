import 'entities.dart';
import 'enums.dart';

/// Progress of a site or a trade: the mean progress of its tasks. A task
/// counts for 100 % only once it is validated; until then its declared
/// progress is capped at 95 %, because unchecked work is not finished work.
double taskShare(Task task) => switch (task.status) {
      TaskStatus.terminee => 1,
      TaskStatus.aFaire => 0,
      TaskStatus.aValider => .95,
      _ => task.progress.clamp(0, 95) / 100,
    };

double overallProgress(Iterable<Task> tasks) {
  if (tasks.isEmpty) return 0;
  return tasks.map(taskShare).reduce((a, b) => a + b) / tasks.length;
}

/// Progress by trade ("lot"), in alphabetical order; tasks without a trade
/// come last under an empty name.
Map<String, double> progressByLot(Iterable<Task> tasks) {
  final groups = <String, List<Task>>{};
  for (final task in tasks) {
    groups.putIfAbsent(task.lot.trim(), () => []).add(task);
  }
  final names = groups.keys.toList()
    ..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
  return {for (final name in names) name: overallProgress(groups[name]!)};
}
