import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../data/api_client.dart';
import '../../data/local_database.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import 'cord.dart';

/// Horizontal margin of every page.
const gutter = 18.0;

/// Text fields and pages stop growing past this width on a tablet.
const readingWidth = 720.0;

/// Centres [child] on wide screens.
class Reading extends StatelessWidget {
  const Reading({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
        heightFactor: 1,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: readingWidth),
            child: child),
      );
}

/// Horizontal padding that centres a scrolling page on wide screens while
/// the whole width keeps scrolling.
EdgeInsets pagePadding(BuildContext context,
    {double top = 16, double bottom = 32}) {
  final spare = (MediaQuery.sizeOf(context).width - readingWidth) / 2;
  final side = spare > 0 ? spare + gutter : gutter;
  return EdgeInsets.fromLTRB(
      side, top, side, bottom + MediaQuery.paddingOf(context).bottom);
}

/// A white sheet with rounded corners, tappable when [onTap] is given.
class Sheet extends StatelessWidget {
  const Sheet(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(16),
      this.color});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
        color: color ?? Palette.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

/// Rows on one sheet, separated by hairlines.
class SheetList extends StatelessWidget {
  const SheetList({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Sheet(
        padding: EdgeInsets.zero,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(indent: 16, endIndent: 16),
            child,
          ],
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 10),
        child: Row(children: [
          Expanded(
              child: Semantics(
                  header: true, child: Text(text, style: Type.section))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// A status in words, with a mark whose shape alone already tells it apart.
class ToneChip extends StatelessWidget {
  const ToneChip(this.label, this.tone, {super.key, this.icon});
  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
            color: tone.wash, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: tone.ink),
            const SizedBox(width: 5),
          ],
          Flexible(
              child: Text(label, style: Type.label.copyWith(color: tone.ink))),
        ]),
      );
}

IconData taskIcon(TaskStatus status) => switch (status) {
      TaskStatus.aFaire => PhosphorIconsBold.circle,
      TaskStatus.enCours => PhosphorIconsFill.circleHalf,
      TaskStatus.bloquee => PhosphorIconsFill.prohibit,
      TaskStatus.aValider => PhosphorIconsFill.sealQuestion,
      TaskStatus.terminee => PhosphorIconsFill.checkCircle,
    };

class TaskStatusChip extends StatelessWidget {
  const TaskStatusChip(this.status, {super.key});
  final TaskStatus status;
  @override
  Widget build(BuildContext context) =>
      ToneChip(status.label, Palette.of(context).task(status),
          icon: taskIcon(status));
}

/// One to four bars, like a signal: priority reads without its colour.
class PriorityMark extends StatelessWidget {
  const PriorityMark(this.priority, {super.key, this.showLabel = true});
  final Priority priority;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final tone = palette.priority(priority);
    return Semantics(
      label: 'Priorité ${priority.label.toLowerCase()}',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var bar = 0; bar < 4; bar++)
                Container(
                  width: 3.5,
                  height: 5 + bar * 3,
                  margin: const EdgeInsets.only(right: 1.5),
                  decoration: BoxDecoration(
                      color: bar <= priority.index ? tone.ink : palette.line,
                      borderRadius: BorderRadius.circular(1)),
                ),
            ],
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 5),
          Text(priority.label, style: Type.label.copyWith(color: tone.ink)),
        ],
      ]),
    );
  }
}

/// Tells that a record still waits on this device, or needs a decision.
class LocalStateMark extends StatelessWidget {
  const LocalStateMark(this.state, {super.key});
  final LocalState state;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return switch (state) {
      LocalState.synced => const SizedBox.shrink(),
      LocalState.waiting =>
        ToneChip('À envoyer', palette.neutral, icon: PhosphorIconsBold.arrowUp),
      LocalState.conflict =>
        ToneChip('Conflit', palette.red, icon: PhosphorIconsBold.gitFork),
    };
  }
}

class Initials extends StatelessWidget {
  const Initials(this.name, {super.key, this.size = 40});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final letters = words.isEmpty
        ? '?'
        : words.first.characters.first +
            (words.length > 1 ? words.last.characters.first : '');
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: palette.accentWash,
            borderRadius: BorderRadius.circular(size * .3)),
        child: Text(letters.toUpperCase(),
            textScaler: TextScaler.noScaling,
            style: Type.label
                .copyWith(color: palette.accentInk, fontSize: size * .36)),
      ),
    );
  }
}

/// An empty list says what will appear there and how to begin.
class EmptyNote extends StatelessWidget {
  const EmptyNote(
      {super.key,
      required this.icon,
      required this.title,
      required this.text,
      this.action});
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 12),
      child: Column(children: [
        Icon(icon, size: 40, color: palette.accentInk),
        const SizedBox(height: 14),
        Text(title, style: Type.section, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(text,
            textAlign: TextAlign.center,
            style: Type.body.copyWith(color: palette.inkSoft)),
        if (action != null) ...[const SizedBox(height: 20), action!],
      ]),
    );
  }
}

/// Clock and battery icons that stay readable on what lies behind them.
class StatusBarOn extends StatelessWidget {
  const StatusBarOn(this.background, {super.key, required this.child});
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: background.computeLuminance() > .3
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: child,
      );
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
      child: Padding(padding: EdgeInsets.all(48), child: CordLoader()));
}

/// Label and value on one line, or stacked when the text is large.
class Fact extends StatelessWidget {
  const Fact(this.label, this.value, {super.key, this.child});
  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style:
                      Type.small.copyWith(color: Palette.of(context).inkSoft))),
          const SizedBox(width: 12),
          Expanded(
              flex: 3,
              child: child == null
                  ? Text(value!, style: Type.strong.copyWith(fontSize: 15))
                  : Align(alignment: Alignment.centerLeft, child: child)),
        ]),
      );
}

/// A button that shows the cord while its work runs and reports failures.
class ActionButton extends StatefulWidget {
  const ActionButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon,
      this.quiet = false});
  final String label;
  final IconData? icon;
  final Future<void> Function()? onPressed;

  /// Outlined instead of filled.
  final bool quiet;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    await attempt(context, widget.onPressed!);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final child = _busy
        ? CordLoader(
            width: 56, color: widget.quiet ? palette.ink : palette.inkSoft)
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 22),
              const SizedBox(width: 9),
            ],
            Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
          ]);
    final onPressed = _busy || widget.onPressed == null ? null : _run;
    return widget.quiet
        ? OutlinedButton(onPressed: onPressed, child: child)
        : FilledButton(onPressed: onPressed, child: child);
  }
}

/// Runs [work]; a failure becomes a message instead of an exception.
/// Returns whether it succeeded.
Future<bool> attempt(BuildContext context, Future<void> Function() work,
    {String? done}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await work();
    if (done != null) say(messenger, done);
    return true;
  } on Exception catch (error) {
    say(messenger, failureText(error));
    return false;
  }
}

void say(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<bool> confirm(BuildContext context,
        {required String title,
        required String text,
        required String action,
        bool danger = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
            style: danger
                ? FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFB3202C),
                    foregroundColor: Colors.white)
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// A choice among a few values, as large chips.
class ChoiceBar<T> extends StatelessWidget {
  const ChoiceBar(
      {super.key,
      required this.values,
      required this.label,
      required this.selected,
      required this.onSelected,
      this.scroll = false});
  final List<T> values;
  final String Function(T value) label;
  final T selected;
  final ValueChanged<T> onSelected;

  /// One scrolling line instead of several lines.
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final chips = [
      for (final value in values)
        Semantics(
          button: true,
          selected: value == selected,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelected(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
              decoration: BoxDecoration(
                color: value == selected ? palette.accent : palette.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: value == selected ? palette.accent : palette.line,
                    width: 1.4),
              ),
              child: Text(label(value),
                  style: Type.strong.copyWith(
                      fontSize: 15,
                      color:
                          value == selected ? palette.onAccent : palette.ink)),
            ),
          ),
        ),
    ];
    return scroll
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(children: [
              for (final chip in chips)
                Padding(padding: const EdgeInsets.only(right: 8), child: chip),
            ]),
          )
        : Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}

/// List items arrive one after the other, once.
class Arrive extends StatefulWidget {
  const Arrive({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 320 + widget.index.clamp(0, 8) * 45));
  late final _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
          (widget.index.clamp(0, 8) * 45) /
              (320 + widget.index.clamp(0, 8) * 45),
          1,
          curve: Curves.easeOutCubic));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, .08), end: Offset.zero)
              .animate(_curve),
          child: widget.child,
        ),
      );
}
