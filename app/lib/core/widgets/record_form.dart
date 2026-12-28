import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../data/api_client.dart';
import '../../data/providers.dart';
import '../format.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import 'parts.dart';

enum FormKind { line, paragraph, day, person, choice, number }

/// One line of a form. Limits, choices and obligations come from the shared
/// `entitySpecs`, so a form cannot disagree with the server.
class FormLine {
  const FormLine(this.field, this.label, this.kind,
      {this.hint, this.suggestions = const []});
  final String field;
  final String label;
  final FormKind kind;
  final String? hint;
  final List<String> suggestions;
}

/// The page used to write any shared record.
class RecordForm extends ConsumerStatefulWidget {
  const RecordForm({
    super.key,
    required this.title,
    required this.type,
    required this.lines,
    required this.submitLabel,
    required this.onSubmit,
    this.projectId,
    this.initial = const {},
    this.header,
    this.lockedPerson,
  });

  final String title;
  final EntityType type;
  final List<FormLine> lines;
  final String submitLabel;

  /// Receives every field of [lines].
  final Future<void> Function(Json values) onSubmit;
  final String? projectId;
  final Json initial;
  final Widget? header;

  /// When set, the person field shows only this participant.
  final String? lockedPerson;

  @override
  ConsumerState<RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends ConsumerState<RecordForm> {
  late final Map<String, FieldSpec> _specs = entitySpecs[widget.type]!;
  late final Json _values = {
    for (final line in widget.lines)
      line.field: widget.initial.containsKey(line.field)
          ? widget.initial[line.field]
          : _specs[line.field]!.defaultValue,
  };
  late final _texts = {
    for (final line in widget.lines)
      if (line.kind case FormKind.line || FormKind.paragraph || FormKind.number)
        line.field: TextEditingController(text: '${_values[line.field] ?? ''}'),
  };
  final _keys = <String, GlobalKey>{};
  Map<String, String> _errors = {};
  bool _dirty = false;
  bool _done = false;

  @override
  void dispose() {
    for (final text in _texts.values) {
      text.dispose();
    }
    super.dispose();
  }

  void _set(String field, Object? value) => setState(() {
        _dirty = true;
        _values[field] = value;
        _errors = {..._errors}..remove(field);
      });

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final values = {
      for (final line in widget.lines)
        line.field: _values[line.field] is String
            ? (_values[line.field] as String).trim()
            : _values[line.field],
    };
    final errors = validateFields(widget.type, values, creating: false)
      ..addAll(validateRecord(widget.type, {...widget.initial, ...values}));
    if (errors.isEmpty) {
      try {
        await widget.onSubmit(values);
        _done = true;
        if (mounted) Navigator.of(context).pop();
        return;
      } on ApiFailure catch (failure) {
        final shown = {
          for (final MapEntry(:key, :value) in failure.fields.entries)
            if (values.containsKey(key)) key: value,
        };
        if (shown.isEmpty) rethrow;
        errors.addAll(shown);
      }
    }
    if (!mounted) return;
    setState(() => _errors = errors);
    final first =
        widget.lines.where((l) => errors.containsKey(l.field)).firstOrNull;
    final target = first == null ? null : _keys[first.field]?.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(target,
          duration: const Duration(milliseconds: 300), alignment: .2);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_dirty || _done,
        onPopInvokedWithResult: (popped, _) async {
          if (popped || _done) return;
          final leave = await confirm(context,
              title: 'Quitter sans enregistrer ?',
              text: 'Votre saisie sera perdue.',
              action: 'Quitter',
              danger: true);
          if (leave && context.mounted) {
            _done = true;
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(widget.title)),
          body: Column(children: [
            Expanded(
              child: ListView(
                padding: pagePadding(context, top: 6, bottom: 20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  if (widget.header != null) widget.header!,
                  for (final line in widget.lines)
                    Padding(
                      key: _keys.putIfAbsent(line.field, GlobalKey.new),
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _line(line),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(gutter, 8, gutter, 14),
              child: Reading(
                child: SizedBox(
                  width: double.infinity,
                  child: ActionButton(
                      label: widget.submitLabel, onPressed: _submit),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _line(FormLine line) {
    final palette = Palette.of(context);
    final spec = _specs[line.field]!;
    final error = _errors[line.field];
    final required = spec.required;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(required ? '${line.label} (obligatoire)' : line.label,
            style: Type.label.copyWith(color: palette.ink, fontSize: 14.5)),
      ),
      switch (line.kind) {
        FormKind.line || FormKind.paragraph || FormKind.number => Semantics(
            label: line.label,
            child: TextField(
              controller: _texts[line.field],
              maxLines: line.kind == FormKind.paragraph ? 6 : 1,
              minLines: line.kind == FormKind.paragraph ? 3 : 1,
              keyboardType: switch (line.kind) {
                FormKind.number =>
                  const TextInputType.numberWithOptions(signed: true),
                FormKind.paragraph => TextInputType.multiline,
                _ => TextInputType.text,
              },
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                if (spec.type == FieldType.text && spec.max != null)
                  LengthLimitingTextInputFormatter(spec.max!.toInt()),
                if (line.kind == FormKind.number)
                  FilteringTextInputFormatter.allow(RegExp('[0-9-]')),
              ],
              decoration:
                  InputDecoration(hintText: line.hint, errorText: error),
              onChanged: (text) => _set(
                  line.field,
                  line.kind == FormKind.number
                      ? int.tryParse(text) ?? spec.defaultValue
                      : text),
            ),
          ),
        FormKind.day => _dayField(line, required),
        FormKind.person => _personField(line),
        FormKind.choice => ChoiceBar<Enum>(
            values: spec.choices,
            label: (value) => (value as Labelled).label,
            // Not firstWhere: its orElse would need the exact enum type.
            selected: spec.choices
                    .where((c) => c.name == _values[line.field])
                    .firstOrNull ??
                spec.choices.first,
            onSelected: (value) => _set(line.field, value.name),
          ),
      },
      if (line.suggestions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(spacing: 8, children: [
            for (final suggestion in line.suggestions.take(6))
              ActionChip(
                label: Text(suggestion),
                backgroundColor: palette.surface,
                side: BorderSide(color: palette.line),
                labelStyle: Type.small.copyWith(color: palette.ink),
                onPressed: () {
                  _texts[line.field]!.text = suggestion;
                  _set(line.field, suggestion);
                },
              ),
          ]),
        ),
      if (error != null &&
          !const {FormKind.line, FormKind.paragraph, FormKind.number}
              .contains(line.kind))
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child:
              Text(error, style: Type.small.copyWith(color: palette.red.ink)),
        ),
    ]);
  }

  Widget _picker(
          {required IconData icon,
          required String text,
          required bool empty,
          required VoidCallback onTap,
          VoidCallback? onClear}) =>
      _PickerField(
          icon: icon, text: text, empty: empty, onTap: onTap, onClear: onClear);

  Widget _dayField(FormLine line, bool required) {
    final value = _values[line.field] as String?;
    final day = value == null ? null : DateTime.parse(value);
    return _picker(
      icon: PhosphorIconsRegular.calendarBlank,
      text: day == null
          ? 'Choisir une date'
          : capitalise('${longDay(day)} ${day.year}'),
      empty: day == null,
      onClear: required || day == null ? null : () => _set(line.field, null),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: day ?? today(ref),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) _set(line.field, dayString(picked));
      },
    );
  }

  Widget _personField(FormLine line) {
    final crew = ref.watch(crewProvider(widget.projectId!));
    final value = _values[line.field] as String?;
    return _picker(
      icon: PhosphorIconsRegular.user,
      text: value == null ? 'Choisir une personne' : crew.nameOf(value),
      empty: value == null,
      onClear: value == null || widget.lockedPerson != null
          ? null
          : () => _set(line.field, null),
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => _PersonSheet(
              people: crew.active
                  .where((m) =>
                      widget.lockedPerson == null ||
                      m.userId == widget.lockedPerson)
                  .toList()),
        );
        if (picked != null) _set(line.field, picked);
      },
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField(
      {required this.icon,
      required this.text,
      required this.empty,
      required this.onTap,
      this.onClear});
  final IconData icon;
  final String text;
  final bool empty;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.line, width: 1.4)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(children: [
            const SizedBox(width: 14),
            Icon(icon, color: palette.inkSoft),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(text,
                    style: Type.body.copyWith(
                        color: empty ? palette.inkSoft : palette.ink)),
              ),
            ),
            if (onClear != null)
              IconButton(
                  tooltip: 'Effacer',
                  onPressed: onClear,
                  icon: const Icon(PhosphorIconsRegular.x, size: 20)),
          ]),
        ),
      ),
    );
  }
}

class _PersonSheet extends StatelessWidget {
  const _PersonSheet({required this.people});
  final List<Member> people;

  @override
  Widget build(BuildContext context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          for (final person in people)
            ListTile(
              minTileHeight: 64,
              leading: Initials(person.name),
              title: Text(person.name, style: Type.strong),
              subtitle: Text([
                person.role.label,
                if (person.lot.isNotEmpty) person.lot,
                if (person.company.isNotEmpty) person.company,
              ].join(' · ')),
              onTap: () => Navigator.pop(context, person.userId),
            ),
        ],
      );
}
