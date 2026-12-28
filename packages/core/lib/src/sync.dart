import 'entities.dart';

enum OperationKind { create, update, delete }

/// One write, whether it is sent at once or replayed after a day offline.
///
/// [id] makes it idempotent: the server answers a repeated operation with the
/// first result instead of applying it twice.
class Operation {
  const Operation({
    required this.id,
    required this.kind,
    required this.type,
    required this.entityId,
    required this.projectId,
    this.baseRev = 0,
    this.data = const {},
  });

  factory Operation.fromJson(Json json) => Operation(
        id: json['id'] as String,
        kind: OperationKind.values.byName(json['kind'] as String),
        type: EntityType.values.byName(json['type'] as String),
        entityId: json['entityId'] as String,
        projectId: json['projectId'] as String,
        baseRev: json['baseRev'] as int? ?? 0,
        data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
      );

  final String id;
  final OperationKind kind;
  final EntityType type;
  final String entityId;
  final String projectId;

  /// Revision of the record the author was looking at.
  final int baseRev;

  /// The whole record for a creation, only the changed fields for an update.
  final Json data;

  Json toJson() => {
        'id': id,
        'kind': kind.name,
        'type': type.name,
        'entityId': entityId,
        'projectId': projectId,
        'baseRev': baseRev,
        'data': data,
      };
}

enum OutcomeStatus {
  /// Applied to the revision the author knew.
  applied,

  /// Applied beside somebody else's change to other fields.
  merged,

  /// Not applied: somebody changed the same field in the meantime.
  conflict,

  /// Not applied: refused by a permission, a rule or validation.
  rejected,
}

class Outcome {
  const Outcome(this.operationId, this.status,
      {this.row, this.conflictingFields = const [], this.message, this.errors});

  factory Outcome.fromJson(Json json) => Outcome(
        json['operationId'] as String,
        OutcomeStatus.values.byName(json['status'] as String),
        row: (json['row'] as Map?)?.cast<String, dynamic>(),
        conflictingFields:
            (json['conflictingFields'] as List?)?.cast<String>() ?? const [],
        message: json['message'] as String?,
        errors: (json['errors'] as Map?)?.cast<String, String>(),
      );

  final String operationId;
  final OutcomeStatus status;

  /// The record as the server now holds it.
  final Json? row;
  final List<String> conflictingFields;
  final String? message;
  final Map<String, String>? errors;

  bool get succeeded =>
      status == OutcomeStatus.applied || status == OutcomeStatus.merged;

  Json toJson() => {
        'operationId': operationId,
        'status': status.name,
        if (row != null) 'row': row,
        if (conflictingFields.isNotEmpty)
          'conflictingFields': conflictingFields,
        if (message != null) 'message': message,
        if (errors != null) 'errors': errors,
      };
}

/// Whether [kind] on [type] may be prepared without a connection: the site
/// journal, photos, observations and task status updates.
bool worksOffline(EntityType type, OperationKind kind, Json data) =>
    switch (type) {
      EntityType.journalEntry ||
      EntityType.observation ||
      EntityType.photo =>
        kind != OperationKind.delete,
      EntityType.task => kind == OperationKind.update &&
          data.keys
              .every(const {'status', 'progress', 'blockedReason'}.contains),
      _ => false,
    };
