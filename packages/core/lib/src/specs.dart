import 'entities.dart';
import 'enums.dart';

enum FieldType { text, integer, decimal, day, instant, id, choice }

/// What one field accepts. The server validates every write against it and
/// the app uses the same limits in its forms.
class FieldSpec {
  const FieldSpec(
    this.type, {
    this.required = false,
    this.max,
    this.min,
    this.choices = const [],
    this.defaultValue,
    this.createOnly = false,
  });

  final FieldType type;
  final bool required;

  /// Longest text, or largest number.
  final num? max;
  final num? min;
  final List<Enum> choices;
  final Object? defaultValue;

  /// Set once at creation, then fixed.
  final bool createOnly;
}

const _title = FieldSpec(FieldType.text, required: true, max: 160);
const _short = FieldSpec(FieldType.text, max: 120, defaultValue: '');
const _long = FieldSpec(FieldType.text, max: 8000, defaultValue: '');
const _day = FieldSpec(FieldType.day);
const _person = FieldSpec(FieldType.id);
const _parentRef = FieldSpec(FieldType.id, createOnly: true);

const Map<EntityType, Map<String, FieldSpec>> entitySpecs = {
  EntityType.project: {
    'name': _title,
    'reference': _short,
    'address': FieldSpec(FieldType.text, max: 240, defaultValue: ''),
    'description': _long,
    'startDate': _day,
    'endDate': _day,
    'status': FieldSpec(FieldType.choice,
        choices: ProjectStatus.values, defaultValue: 'enCours'),
  },
  EntityType.member: {
    'role': FieldSpec(FieldType.choice, choices: Role.values, required: true),
    'lot': _short,
  },
  EntityType.task: {
    'title': _title,
    'description': _long,
    'lot': _short,
    'zone': _short,
    'assigneeId': _person,
    'priority': FieldSpec(FieldType.choice,
        choices: Priority.values, defaultValue: 'normale'),
    'dueDate': _day,
    'status': FieldSpec(FieldType.choice,
        choices: TaskStatus.values, defaultValue: 'aFaire'),
    'progress': FieldSpec(FieldType.integer, min: 0, max: 100, defaultValue: 0),
    'blockedReason': FieldSpec(FieldType.text, max: 500, defaultValue: ''),
  },
  EntityType.intervention: {
    'title': _title,
    'lot': _short,
    'zone': _short,
    'assigneeId': _person,
    'startDate': FieldSpec(FieldType.day, required: true),
    'endDate': FieldSpec(FieldType.day, required: true),
    'note': _long,
    'status': FieldSpec(FieldType.choice,
        choices: InterventionStatus.values, defaultValue: 'planifiee'),
  },
  EntityType.document: {
    'title': _title,
    'category': FieldSpec(FieldType.choice,
        choices: DocumentCategory.values, required: true, createOnly: true),
    'lot': _short,
    'description': _long,
    'fileId': FieldSpec(FieldType.id, required: true, createOnly: true),
  },
  EntityType.documentVersion: {
    'documentId': FieldSpec(FieldType.id, required: true, createOnly: true),
    'fileId': FieldSpec(FieldType.id, required: true, createOnly: true),
    'indice': FieldSpec(FieldType.text, max: 8, defaultValue: ''),
    'note': FieldSpec(FieldType.text, max: 1000, defaultValue: ''),
    'visa': FieldSpec(FieldType.choice,
        choices: Visa.values, defaultValue: 'enAttente'),
    'visaNote': FieldSpec(FieldType.text, max: 1000, defaultValue: ''),
  },
  EntityType.observation: {
    'title': _title,
    'description': _long,
    'zone': _short,
    'category': FieldSpec(FieldType.choice,
        choices: ObservationCategory.values, defaultValue: 'qualite'),
    'severity': FieldSpec(FieldType.choice,
        choices: Severity.values, defaultValue: 'mineure'),
    'status': FieldSpec(FieldType.choice,
        choices: ObservationStatus.values, defaultValue: 'ouverte'),
    'assigneeId': _person,
    'dueDate': _day,
    'documentId': _parentRef,
    'pinX': FieldSpec(FieldType.decimal, min: 0, max: 1, createOnly: true),
    'pinY': FieldSpec(FieldType.decimal, min: 0, max: 1, createOnly: true),
  },
  EntityType.correctiveAction: {
    'observationId': FieldSpec(FieldType.id, required: true, createOnly: true),
    'description': FieldSpec(FieldType.text, required: true, max: 2000),
    'assigneeId': _person,
    'dueDate': _day,
    'status': FieldSpec(FieldType.choice,
        choices: ActionStatus.values, defaultValue: 'aRealiser'),
    'resultNote': FieldSpec(FieldType.text, max: 2000, defaultValue: ''),
  },
  EntityType.journalEntry: {
    'date': FieldSpec(FieldType.day, required: true),
    'weather': FieldSpec(FieldType.choice,
        choices: Weather.values, defaultValue: 'soleil'),
    'temperature': FieldSpec(FieldType.integer, min: -40, max: 60),
    'workforce':
        FieldSpec(FieldType.integer, min: 0, max: 5000, defaultValue: 0),
    'workDone': FieldSpec(FieldType.text, required: true, max: 8000),
    'deliveries': FieldSpec(FieldType.text, max: 2000, defaultValue: ''),
    'incidents': FieldSpec(FieldType.text, max: 4000, defaultValue: ''),
  },
  EntityType.photo: {
    'fileId': FieldSpec(FieldType.id, required: true, createOnly: true),
    'caption': FieldSpec(FieldType.text, max: 500, defaultValue: ''),
    'zone': _short,
    'takenAt': FieldSpec(FieldType.instant, createOnly: true),
    'parentType': FieldSpec(FieldType.text, max: 40, createOnly: true),
    'parentId': _parentRef,
  },
  EntityType.visit: {
    'date': FieldSpec(FieldType.day, required: true),
    'purpose': _title,
    'attendees': FieldSpec(FieldType.text, max: 1000, defaultValue: ''),
    'findings': _long,
    'status': FieldSpec(FieldType.choice,
        choices: VisitStatus.values, defaultValue: 'planifiee'),
  },
  EntityType.meeting: {
    'date': FieldSpec(FieldType.day, required: true),
    'subject': _title,
    'attendees': FieldSpec(FieldType.text, max: 1000, defaultValue: ''),
    'minutes': _long,
    'decisions': _long,
    'nextDate': _day,
    'status': FieldSpec(FieldType.choice,
        choices: MeetingStatus.values, defaultValue: 'brouillon'),
  },
  EntityType.comment: {
    'parentType':
        FieldSpec(FieldType.text, required: true, max: 40, createOnly: true),
    'parentId': FieldSpec(FieldType.id, required: true, createOnly: true),
    'body': FieldSpec(FieldType.text, required: true, max: 4000),
  },
};

/// Kinds of records that can carry a discussion.
const discussable = {
  EntityType.project,
  EntityType.task,
  EntityType.intervention,
  EntityType.document,
  EntityType.observation,
  EntityType.visit,
  EntityType.meeting,
};

/// Kinds of records that can carry photos.
const photographable = {
  EntityType.task,
  EntityType.observation,
  EntityType.correctiveAction,
  EntityType.journalEntry,
  EntityType.visit,
};

final _uuid =
    RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
final _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _instantPattern =
    RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$');

bool isUuid(Object? value) => value is String && _uuid.hasMatch(value);

/// `YYYY-MM-DD` of [date].
String dayString(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

bool _isRealDay(String value) {
  if (!_dayPattern.hasMatch(value)) return false;
  final date = DateTime.tryParse(value);
  // DateTime.parse turns 31 February into March instead of failing.
  return date != null && dayString(date) == value;
}

/// Checks [data] against the spec of [type].
///
/// Returns the problems by field, in French, empty when all is well. With
/// [creating], required fields must be present; otherwise only the given
/// fields are checked and create-only fields are refused.
Map<String, String> validateFields(EntityType type, Json data,
    {required bool creating}) {
  final specs = entitySpecs[type]!;
  final errors = <String, String>{};
  for (final key in data.keys) {
    final spec = specs[key];
    if (spec == null) {
      errors[key] = 'Champ inconnu.';
    } else if (!creating && spec.createOnly) {
      errors[key] = 'Ce champ ne peut plus être modifié.';
    } else {
      final problem = _checkValue(spec, data[key]);
      if (problem != null) errors[key] = problem;
    }
  }
  if (creating) {
    for (final MapEntry(:key, value: spec) in specs.entries) {
      if (spec.required && !data.containsKey(key)) {
        errors[key] = 'Ce champ est obligatoire.';
      }
    }
  }
  return errors;
}

String? _checkValue(FieldSpec spec, Object? value) {
  if (value == null) {
    if (spec.required) return 'Ce champ est obligatoire.';
    return spec.defaultValue == null ? null : 'Valeur manquante.';
  }
  switch (spec.type) {
    case FieldType.text:
      if (value is! String) return 'Texte attendu.';
      if (spec.required && value.trim().isEmpty) {
        return 'Ce champ est obligatoire.';
      }
      if (spec.max != null && value.length > spec.max!) {
        return '${spec.max} caractères au maximum.';
      }
    case FieldType.integer:
      if (value is! int) return 'Nombre entier attendu.';
      return _checkRange(spec, value);
    case FieldType.decimal:
      if (value is! num || !value.isFinite) return 'Nombre attendu.';
      return _checkRange(spec, value);
    case FieldType.day:
      if (value is! String || !_isRealDay(value)) return 'Date invalide.';
    case FieldType.instant:
      if (value is! String ||
          !_instantPattern.hasMatch(value) ||
          DateTime.tryParse(value) == null) {
        return 'Date et heure invalides.';
      }
    case FieldType.id:
      if (!isUuid(value)) return 'Identifiant invalide.';
    case FieldType.choice:
      if (!spec.choices.any((choice) => choice.name == value)) {
        return 'Choix inconnu.';
      }
  }
  return null;
}

String? _checkRange(FieldSpec spec, num value) {
  if (spec.min != null && value < spec.min!) return 'Minimum ${spec.min}.';
  if (spec.max != null && value > spec.max!) return 'Maximum ${spec.max}.';
  return null;
}

/// Rules that involve several fields of the complete record [row].
Map<String, String> validateRecord(EntityType type, Json row) {
  String? start;
  String? end;
  if (type == EntityType.intervention || type == EntityType.project) {
    start = row['startDate'] as String?;
    end = row['endDate'] as String?;
  }
  if (start != null && end != null && end.compareTo(start) < 0) {
    return {'endDate': 'La fin doit suivre le début.'};
  }
  if (type == EntityType.task &&
      row['status'] == TaskStatus.bloquee.name &&
      (row['blockedReason'] as String? ?? '').trim().isEmpty) {
    return {'blockedReason': 'Indiquez ce qui bloque la tâche.'};
  }
  if (type == EntityType.observation &&
      ((row['pinX'] == null) != (row['pinY'] == null) ||
          (row['pinX'] != null && row['documentId'] == null))) {
    return {'pinX': 'Le repère doit être placé sur un plan.'};
  }
  if ((type == EntityType.photo || type == EntityType.comment) &&
      (row['parentType'] == null) != (row['parentId'] == null)) {
    return {'parentId': "L'élément rattaché est incomplet."};
  }
  return {};
}

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

String? checkEmail(String? value) {
  final email = value?.trim() ?? '';
  return email.length <= 254 && _email.hasMatch(email)
      ? null
      : 'Adresse e-mail invalide.';
}

/// Length matters more than symbols: a sentence is easier to type with gloves
/// off once a month than a short riddle.
String? checkPassword(String? value) {
  final password = value ?? '';
  if (password.length < 10) return '10 caractères au minimum.';
  if (password.length > 200) return '200 caractères au maximum.';
  if (password.split('').toSet().length < 5) {
    return 'Mot de passe trop répétitif.';
  }
  return null;
}
