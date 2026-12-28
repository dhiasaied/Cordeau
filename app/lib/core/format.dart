import 'package:intl/intl.dart';

/// Dates and counts as they are said in French.
String longDay(DateTime d) => DateFormat('EEEE d MMMM', 'fr').format(d);
String fullDay(DateTime d) => DateFormat('d MMMM y', 'fr').format(d);
String shortDay(DateTime d) => DateFormat('d MMM', 'fr').format(d);
String hourOf(DateTime d) => DateFormat('HH:mm', 'fr').format(d);

String capitalise(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from [today] to [day]; the UTC detour ignores clock changes.
int daysUntil(DateTime day, DateTime today) =>
    DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;

/// A due date relative to today.
String dueText(DateTime day, DateTime today) => switch (daysUntil(day, today)) {
      0 => "Aujourd'hui",
      1 => 'Demain',
      -1 => 'Hier',
      < 0 && final late => 'Il y a ${-late} jours',
      <= 6 => capitalise(DateFormat('EEEE d', 'fr').format(day)),
      _ => day.year == today.year ? shortDay(day) : fullDay(day),
    };

String periodText(DateTime start, DateTime end) =>
    start == end ? shortDay(start) : '${shortDay(start)} – ${shortDay(end)}';

String momentText(DateTime at, DateTime now) {
  final minutes = now.difference(at).inMinutes;
  if (minutes < 1) return "À l'instant";
  if (minutes < 60) return 'Il y a $minutes min';
  final days = -daysUntil(at, now);
  if (days == 0) return "Aujourd'hui à ${hourOf(at)}";
  if (days == 1) return 'Hier à ${hourOf(at)}';
  return '${at.year == now.year ? shortDay(at) : fullDay(at)} à ${hourOf(at)}';
}

String plural(int count, String one, [String? many]) =>
    '$count ${count < 2 ? one : many ?? '${one}s'}';

String percent(double share) => '${(share * 100).round()} %';
