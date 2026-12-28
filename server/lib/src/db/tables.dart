import 'package:drift/drift.dart';

/// Columns of every record that is shared on a site and synchronised.
///
/// Days are `YYYY-MM-DD` text and instants are ISO 8601 UTC text, exactly as
/// the API sends them. Choices are stored by name and validated against
/// `entitySpecs` before any write.
mixin SharedRecord on Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get createdBy => text().references(Users, #id)();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  /// Counts the writes on this record; the base of conflict detection.
  IntColumn get rev => integer()();

  /// Position in the site's stream of changes; the base of synchronisation.
  IntColumn get seq => integer()();

  /// Set instead of deleting the row, so that devices learn about it.
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UserRow')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text().unique()();
  TextColumn get name => text()();
  TextColumn get company => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get passwordHash => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One signed-in device. Only hashes of its tokens are kept.
@DataClassName('SessionRow')
class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get deviceId => text()();
  TextColumn get accessHash => text().unique()();
  TextColumn get accessExpiresAt => text()();
  TextColumn get refreshHash => text().unique()();

  /// The refresh token used just before; seeing it again means it was copied.
  TextColumn get previousRefreshHash => text().nullable().unique()();
  TextColumn get refreshExpiresAt => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get reference => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get status => text()();
  TextColumn get createdBy => text().references(Users, #id)();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  IntColumn get rev => integer()();
  IntColumn get seq => integer()();
  TextColumn get deletedAt => text().nullable()();

  /// Last value given to `seq` on this site.
  IntColumn get lastSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MemberRow')
@TableIndex(name: 'members_sync', columns: {#projectId, #seq})
class Members extends Table with SharedRecord {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get role => text()();
  TextColumn get lot => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {projectId, userId},
      ];
}

@DataClassName('InvitationRow')
class Invitations extends Table {
  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get email => text()();
  TextColumn get role => text()();
  TextColumn get lot => text().withDefault(const Constant(''))();
  TextColumn get codeHash => text().unique()();
  TextColumn get createdBy => text().references(Users, #id)();
  TextColumn get createdAt => text()();
  TextColumn get expiresAt => text()();
  TextColumn get acceptedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TaskRow')
@TableIndex(name: 'tasks_sync', columns: {#projectId, #seq})
class Tasks extends Table with SharedRecord {
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get lot => text().withDefault(const Constant(''))();
  TextColumn get zone => text().withDefault(const Constant(''))();
  TextColumn get assigneeId => text().nullable().references(Users, #id)();
  TextColumn get priority => text()();
  TextColumn get dueDate => text().nullable()();
  TextColumn get status => text()();
  IntColumn get progress =>
      integer().withDefault(const Constant(0)).customConstraint(
          'NOT NULL DEFAULT 0 CHECK (progress BETWEEN 0 AND 100)')();
  TextColumn get blockedReason => text().withDefault(const Constant(''))();
}

@DataClassName('InterventionRow')
@TableIndex(name: 'interventions_sync', columns: {#projectId, #seq})
class Interventions extends Table with SharedRecord {
  TextColumn get title => text()();
  TextColumn get lot => text().withDefault(const Constant(''))();
  TextColumn get zone => text().withDefault(const Constant(''))();
  TextColumn get assigneeId => text().nullable().references(Users, #id)();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get status => text()();

  @override
  List<String> get customConstraints => ['CHECK (end_date >= start_date)'];
}

/// Metadata of an uploaded file; its bytes live in the storage folder.
@DataClassName('FileRow')
class StoredFiles extends Table {
  @override
  String get tableName => 'files';

  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get uploadedBy => text().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get mime => text()();
  IntColumn get size => integer()();
  TextColumn get sha256 => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DocumentRow')
@TableIndex(name: 'documents_sync', columns: {#projectId, #seq})
class Documents extends Table with SharedRecord {
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get lot => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// The file of the current version.
  TextColumn get fileId => text().references(StoredFiles, #id)();
  IntColumn get versionNumber => integer().withDefault(const Constant(1))();
}

@DataClassName('ObservationRow')
@TableIndex(name: 'observations_sync', columns: {#projectId, #seq})
class Observations extends Table with SharedRecord {
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get zone => text().withDefault(const Constant(''))();
  TextColumn get category => text()();
  TextColumn get severity => text()();
  TextColumn get status => text()();
  TextColumn get assigneeId => text().nullable().references(Users, #id)();
  TextColumn get dueDate => text().nullable()();
  TextColumn get documentId => text().nullable().references(Documents, #id)();
  RealColumn get pinX => real().nullable()();
  RealColumn get pinY => real().nullable()();
}

@DataClassName('NotificationRow')
@TableIndex(name: 'notifications_user', columns: {#userId, #createdAt})
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get createdAt => text()();
  TextColumn get readAt => text().nullable()();

  /// Keeps a reminder from being sent twice.
  TextColumn get dedupeKey => text().nullable().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Who changed which field, when. Serves the activity history and tells which
/// fields moved since a device last saw a record.
@DataClassName('ChangeRow')
@TableIndex(name: 'changes_entity', columns: {#entityId, #rev})
@TableIndex(name: 'changes_project', columns: {#projectId, #id})
class Changes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  IntColumn get rev => integer()();
  TextColumn get kind => text()();
  TextColumn get label => text()();
  TextColumn get actorId => text().references(Users, #id)();
  TextColumn get deviceId => text()();

  /// `{"field": [before, after]}`.
  TextColumn get fields => text()();
  TextColumn get at => text()();
}

/// Operations already applied, with their answer, so that a device may safely
/// repeat a request whose answer it never received.
@DataClassName('AppliedOperationRow')
class AppliedOperations extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get outcome => text()();
  TextColumn get at => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Version 2: the complete version ---------------------------------------

@DataClassName('DocumentVersionRow')
@TableIndex(name: 'document_versions_sync', columns: {#projectId, #seq})
class DocumentVersions extends Table with SharedRecord {
  TextColumn get documentId =>
      text().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  TextColumn get fileId => text().references(StoredFiles, #id)();
  TextColumn get indice => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get visa => text()();
  TextColumn get visaNote => text().withDefault(const Constant(''))();
  TextColumn get visaBy => text().nullable().references(Users, #id)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {documentId, number},
      ];
}

@DataClassName('CorrectiveActionRow')
@TableIndex(name: 'corrective_actions_sync', columns: {#projectId, #seq})
class CorrectiveActions extends Table with SharedRecord {
  TextColumn get observationId =>
      text().references(Observations, #id, onDelete: KeyAction.cascade)();
  TextColumn get description => text()();
  TextColumn get assigneeId => text().nullable().references(Users, #id)();
  TextColumn get dueDate => text().nullable()();
  TextColumn get status => text()();
  TextColumn get resultNote => text().withDefault(const Constant(''))();
}

@DataClassName('JournalEntryRow')
@TableIndex(name: 'journal_entries_sync', columns: {#projectId, #seq})
class JournalEntries extends Table with SharedRecord {
  TextColumn get date => text()();
  TextColumn get weather => text()();
  IntColumn get temperature => integer().nullable()();
  IntColumn get workforce => integer().withDefault(const Constant(0))();
  TextColumn get workDone => text()();
  TextColumn get deliveries => text().withDefault(const Constant(''))();
  TextColumn get incidents => text().withDefault(const Constant(''))();
}

/// A photo may stand alone or belong to another record of the same site.
@DataClassName('PhotoRow')
@TableIndex(name: 'photos_sync', columns: {#projectId, #seq})
class Photos extends Table with SharedRecord {
  TextColumn get fileId => text().references(StoredFiles, #id)();
  TextColumn get caption => text().withDefault(const Constant(''))();
  TextColumn get zone => text().withDefault(const Constant(''))();
  TextColumn get takenAt => text().nullable()();
  TextColumn get parentType => text().nullable()();
  TextColumn get parentId => text().nullable()();
}

@DataClassName('VisitRow')
@TableIndex(name: 'visits_sync', columns: {#projectId, #seq})
class Visits extends Table with SharedRecord {
  TextColumn get date => text()();
  TextColumn get purpose => text()();
  TextColumn get attendees => text().withDefault(const Constant(''))();
  TextColumn get findings => text().withDefault(const Constant(''))();
  TextColumn get status => text()();
}

@DataClassName('MeetingRow')
@TableIndex(name: 'meetings_sync', columns: {#projectId, #seq})
class Meetings extends Table with SharedRecord {
  TextColumn get date => text()();
  TextColumn get subject => text()();
  TextColumn get attendees => text().withDefault(const Constant(''))();
  TextColumn get minutes => text().withDefault(const Constant(''))();
  TextColumn get decisions => text().withDefault(const Constant(''))();
  TextColumn get nextDate => text().nullable()();
  TextColumn get status => text()();
}

@DataClassName('CommentRow')
@TableIndex(name: 'comments_sync', columns: {#projectId, #seq})
class Comments extends Table with SharedRecord {
  TextColumn get parentType => text()();
  TextColumn get parentId => text()();
  TextColumn get body => text()();
}
