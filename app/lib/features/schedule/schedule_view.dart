import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';

/// Interventions as cords stretched from their first to their last day.
class ScheduleView extends ConsumerStatefulWidget {
  const ScheduleView({super.key, required this.projectId});
  final String projectId;
  @override
  ConsumerState<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends ConsumerState<ScheduleView> {
  /// Weeks away from the current one.
  int _shift = 0;
  bool _forward = true;

  void _move(int weeks) => setState(() {
        _forward = weeks > 0;
        _shift += weeks;
      });

  @override
  Widget build(BuildContext context) {
    final items = watchRecords(
        ref, EntityType.intervention, widget.projectId, Intervention.new);
    if (items == null) return const Loading();
    final palette = Palette.of(context);
    final now = today(ref);
    // Three weeks on a tablet, two on a phone.
    final days = MediaQuery.sizeOf(context).width >= 700 ? 21 : 14;
    final first =
        DateTime(now.year, now.month, now.day - (now.weekday - 1) + _shift * 7);
    final last = DateTime(first.year, first.month, first.day + days - 1);
    final shown = [
      for (final i in items)
        if (!i.value.endDate.isBefore(first) &&
            !i.value.startDate.isAfter(last))
          i,
    ]..sort((a, b) => a.value.startDate.compareTo(b.value.startDate));
    final later = items
        .where((i) => i.value.startDate.isAfter(last))
        .map((i) => i.value.startDate)
        .fold<DateTime?>(
            null, (min, d) => min == null || d.isBefore(min) ? d : min);

    return ListView(padding: pagePadding(context, bottom: 110), children: [
      Row(children: [
        IconButton.outlined(
            tooltip: 'Semaine précédente',
            onPressed: () => _move(-1),
            icon: const Icon(PhosphorIconsBold.caretLeft)),
        Expanded(
          child: TextButton(
            onPressed: _shift == 0 ? null : () => _move(-_shift),
            child: Column(children: [
              Text(periodText(first, last),
                  style: Type.section.copyWith(color: palette.ink)),
              if (_shift != 0) const Text("Revenir à aujourd'hui"),
            ]),
          ),
        ),
        IconButton.outlined(
            tooltip: 'Semaine suivante',
            onPressed: () => _move(1),
            icon: const Icon(PhosphorIconsBold.caretRight)),
      ]),
      const SizedBox(height: 14),
      ClipRect(
        child: GestureDetector(
          onHorizontalDragEnd: (details) {
            final speed = details.primaryVelocity ?? 0;
            if (speed.abs() > 250) _move(speed < 0 ? 1 : -1);
          },
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                        begin: Offset(_forward ? .12 : -.12, 0),
                        end: Offset.zero)
                    .animate(animation),
                child: child,
              ),
            ),
            child: Sheet(
              key: ValueKey(_shift),
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
              child: _Board(first: first, days: days, today: now, items: shown),
            ),
          ),
        ),
      ),
      if (shown.isEmpty)
        EmptyNote(
          icon: PhosphorIconsRegular.calendarBlank,
          title: 'Aucune intervention sur cette période',
          text: later == null
              ? 'Planifiez la première avec le bouton Ajouter.'
              : 'La prochaine commence ${dueText(later, now).toLowerCase()}.',
        ),
    ]);
  }
}

class _Board extends StatelessWidget {
  const _Board(
      {required this.first,
      required this.days,
      required this.today,
      required this.items});
  final DateTime first;
  final int days;
  final DateTime today;
  final List<Held<Intervention>> items;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return LayoutBuilder(builder: (context, box) {
      final cell = box.maxWidth / days;
      final now = daysUntil(today, first);
      return Stack(children: [
        if (now >= 0 && now < days)
          Positioned(
            left: now * cell,
            width: cell,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: palette.accentWash,
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        Column(children: [
          ExcludeSemantics(
            child: Row(children: [
              for (var i = 0; i < days; i++)
                SizedBox(width: cell, child: _dayHead(palette, i, i == now)),
            ]),
          ),
          const SizedBox(height: 6),
          for (final held in items) _row(context, palette, cell, held.value),
        ]),
      ]);
    });
  }

  Widget _dayHead(Palette palette, int index, bool current) {
    final day = DateTime(first.year, first.month, first.day + index);
    final color = current
        ? palette.accentInk
        : day.weekday >= 6
            ? palette.inkSoft
            : palette.ink;
    return Column(children: [
      Text(DateFormat('E', 'fr').format(day)[0].toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: Type.label.copyWith(color: palette.inkSoft, fontSize: 11.5)),
      const SizedBox(height: 3),
      Text('${day.day}',
          textScaler: TextScaler.noScaling,
          style: Type.label.copyWith(
              color: color,
              fontSize: 13.5,
              fontWeight: day.weekday >= 6 ? FontWeight.w400 : null)),
    ]);
  }

  Widget _row(
      BuildContext context, Palette palette, double cell, Intervention item) {
    final from = daysUntil(item.startDate, first).clamp(0, days - 1);
    final to = daysUntil(item.endDate, first).clamp(0, days - 1);
    final tone = palette.intervention(item.status);
    final width = (to - from + 1) * cell;
    return Semantics(
      button: true,
      label: '${item.title}, ${periodText(item.startDate, item.endDate)}, '
          '${item.status.label}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () =>
            context.push('/chantier/${item.projectId}/intervention/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(children: [
                Expanded(
                    child: Text(item.title,
                        style: Type.strong.copyWith(
                            fontSize: 15,
                            decoration:
                                item.status == InterventionStatus.annulee
                                    ? TextDecoration.lineThrough
                                    : null))),
                const SizedBox(width: 8),
                Text(item.status.label,
                    style: Type.label.copyWith(color: tone.ink)),
              ]),
            ),
            Padding(
              padding: EdgeInsets.only(left: from * cell),
              child: SizedBox(
                width: width,
                child: Cord(
                    progress: 1, height: 26, thickness: 6, color: tone.ink),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
