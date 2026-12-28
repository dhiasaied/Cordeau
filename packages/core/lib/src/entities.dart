import 'enums.dart';

/// Kinds of shared records. The name travels in the API and is stored in both
/// databases, so existing names must not change.
enum EntityType {
  project('Chantier'),
  member('Intervenant'),
  task('Tâche'),
  intervention('Intervention'),
  document('Document'),
  documentVersion('Version'),
  observation('Observation'),
  correctiveAction('Action corrective'),
  journalEntry('Journal'),
  photo('Photo'),
  visit('Visite'),
  meeting('Réunion'),
  comment('Message');

  const EntityType(this.label);
  final String label;
}

typedef Json = Map<String, dynamic>;

/// A typed, read-only view over a record as the API sends it.
///
/// Calendar days are `YYYY-MM-DD` strings (a due date has no time zone);
/// instants are ISO 8601 in UTC.
abstract class Entity {
  const Entity(this.json);
  final Json json;

  String get id => json['id'] as String;
  String get projectId => (json['projectId'] as String?) ?? id;
  String? get createdBy => json['createdBy'] as String?;
  int get rev => (json['rev'] as num?)?.toInt() ?? 0;
  DateTime get createdAt => instant('createdAt') ?? DateTime.utc(1970);
  DateTime get updatedAt => instant('updatedAt') ?? createdAt;

  String text(String key) => (json[key] as String?) ?? '';
  String? maybe(String key) {
    final value = json[key] as String?;
    return value == null || value.isEmpty ? null : value;
  }

  int integer(String key) => (json[key] as num?)?.toInt() ?? 0;
  DateTime? day(String key) =>
      json[key] == null ? null : DateTime.tryParse(json[key] as String);
  DateTime? instant(String key) => day(key)?.toLocal();
}

class Project extends Entity {
  const Project(super.json);
  String get name => text('name');
  String get reference => text('reference');
  String get address => text('address');
  String get description => text('description');
  DateTime? get startDate => day('startDate');
  DateTime? get endDate => day('endDate');
  ProjectStatus get status =>
      enumByName(ProjectStatus.values, json['status'], ProjectStatus.enCours);
}

class Member extends Entity {
  const Member(super.json);
  String get userId => text('userId');
  Role get role => enumByName(Role.values, json['role'], Role.entreprise);
  String get lot => text('lot');
  String get name => text('userName');
  String get company => text('userCompany');
  String get phone => text('userPhone');
  String get email => text('userEmail');
}

class Task extends Entity {
  const Task(super.json);
  String get title => text('title');
  String get description => text('description');
  String get lot => text('lot');
  String get zone => text('zone');
  String? get assigneeId => maybe('assigneeId');
  Priority get priority =>
      enumByName(Priority.values, json['priority'], Priority.normale);
  DateTime? get dueDate => day('dueDate');
  TaskStatus get status =>
      enumByName(TaskStatus.values, json['status'], TaskStatus.aFaire);
  int get progress => integer('progress');
  String get blockedReason => text('blockedReason');

  bool isLate(DateTime today) =>
      status != TaskStatus.terminee &&
      dueDate != null &&
      dueDate!.isBefore(DateTime(today.year, today.month, today.day));
}

class Intervention extends Entity {
  const Intervention(super.json);
  String get title => text('title');
  String get lot => text('lot');
  String get zone => text('zone');
  String? get assigneeId => maybe('assigneeId');
  DateTime get startDate => day('startDate') ?? DateTime(1970);
  DateTime get endDate => day('endDate') ?? startDate;
  String get note => text('note');
  InterventionStatus get status => enumByName(
      InterventionStatus.values, json['status'], InterventionStatus.planifiee);
}

class SiteDocument extends Entity {
  const SiteDocument(super.json);
  String get title => text('title');
  DocumentCategory get category => enumByName(
      DocumentCategory.values, json['category'], DocumentCategory.autre);
  String get lot => text('lot');
  String get description => text('description');
  String get fileId => text('fileId');
  int get versionNumber => integer('versionNumber');
}

class DocumentVersion extends Entity {
  const DocumentVersion(super.json);
  String get documentId => text('documentId');
  int get number => integer('number');
  String get fileId => text('fileId');
  String get indice => text('indice');
  String get note => text('note');
  Visa get visa => enumByName(Visa.values, json['visa'], Visa.enAttente);
  String get visaNote => text('visaNote');
  String? get visaBy => maybe('visaBy');
}

class Observation extends Entity {
  const Observation(super.json);
  String get title => text('title');
  String get description => text('description');
  String get zone => text('zone');
  ObservationCategory get category => enumByName(
      ObservationCategory.values, json['category'], ObservationCategory.autre);
  Severity get severity =>
      enumByName(Severity.values, json['severity'], Severity.mineure);
  ObservationStatus get status => enumByName(
      ObservationStatus.values, json['status'], ObservationStatus.ouverte);
  String? get assigneeId => maybe('assigneeId');
  DateTime? get dueDate => day('dueDate');
  String? get documentId => maybe('documentId');
  double? get pinX => (json['pinX'] as num?)?.toDouble();
  double? get pinY => (json['pinY'] as num?)?.toDouble();
}

class CorrectiveAction extends Entity {
  const CorrectiveAction(super.json);
  String get observationId => text('observationId');
  String get description => text('description');
  String? get assigneeId => maybe('assigneeId');
  DateTime? get dueDate => day('dueDate');
  ActionStatus get status =>
      enumByName(ActionStatus.values, json['status'], ActionStatus.aRealiser);
  String get resultNote => text('resultNote');
}

class JournalEntry extends Entity {
  const JournalEntry(super.json);
  DateTime get date => day('date') ?? createdAt;
  Weather get weather =>
      enumByName(Weather.values, json['weather'], Weather.soleil);
  int? get temperature => (json['temperature'] as num?)?.toInt();
  int get workforce => integer('workforce');
  String get workDone => text('workDone');
  String get deliveries => text('deliveries');
  String get incidents => text('incidents');
}

class Photo extends Entity {
  const Photo(super.json);
  String get fileId => text('fileId');
  String get caption => text('caption');
  String get zone => text('zone');
  DateTime get takenAt => instant('takenAt') ?? createdAt;
  String? get parentType => maybe('parentType');
  String? get parentId => maybe('parentId');
}

class Visit extends Entity {
  const Visit(super.json);
  DateTime get date => day('date') ?? createdAt;
  String get purpose => text('purpose');
  String get attendees => text('attendees');
  String get findings => text('findings');
  VisitStatus get status =>
      enumByName(VisitStatus.values, json['status'], VisitStatus.planifiee);
}

class Meeting extends Entity {
  const Meeting(super.json);
  DateTime get date => day('date') ?? createdAt;
  String get subject => text('subject');
  String get attendees => text('attendees');
  String get minutes => text('minutes');
  String get decisions => text('decisions');
  DateTime? get nextDate => day('nextDate');
  MeetingStatus get status =>
      enumByName(MeetingStatus.values, json['status'], MeetingStatus.brouillon);
}

class Comment extends Entity {
  const Comment(super.json);
  String get parentType => text('parentType');
  String get parentId => text('parentId');
  String get body => text('body');
}
