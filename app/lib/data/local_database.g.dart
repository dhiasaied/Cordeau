// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $RecordsTable extends Records with TableInfo<$RecordsTable, LocalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
      'base', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<LocalState, String> state =
      GeneratedColumn<String>('state', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<LocalState>($RecordsTable.$converterstate);
  @override
  List<GeneratedColumn> get $columns =>
      [type, id, projectId, base, data, state];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'records';
  @override
  VerificationContext validateIntegrity(Insertable<LocalRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('base')) {
      context.handle(
          _baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {type, id};
  @override
  LocalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRecord(
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      base: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base']),
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      state: $RecordsTable.$converterstate.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!),
    );
  }

  @override
  $RecordsTable createAlias(String alias) {
    return $RecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LocalState, String, String> $converterstate =
      const EnumNameConverter<LocalState>(LocalState.values);
}

class LocalRecord extends DataClass implements Insertable<LocalRecord> {
  /// `EntityType.name`.
  final String type;
  final String id;
  final String projectId;

  /// Last state received from the server; null while the record exists only
  /// on this device.
  final String? base;

  /// What the screens show: [base] with the waiting changes on top.
  final String data;
  final LocalState state;
  const LocalRecord(
      {required this.type,
      required this.id,
      required this.projectId,
      this.base,
      required this.data,
      required this.state});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['type'] = Variable<String>(type);
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    if (!nullToAbsent || base != null) {
      map['base'] = Variable<String>(base);
    }
    map['data'] = Variable<String>(data);
    {
      map['state'] =
          Variable<String>($RecordsTable.$converterstate.toSql(state));
    }
    return map;
  }

  RecordsCompanion toCompanion(bool nullToAbsent) {
    return RecordsCompanion(
      type: Value(type),
      id: Value(id),
      projectId: Value(projectId),
      base: base == null && nullToAbsent ? const Value.absent() : Value(base),
      data: Value(data),
      state: Value(state),
    );
  }

  factory LocalRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRecord(
      type: serializer.fromJson<String>(json['type']),
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      base: serializer.fromJson<String?>(json['base']),
      data: serializer.fromJson<String>(json['data']),
      state: $RecordsTable.$converterstate
          .fromJson(serializer.fromJson<String>(json['state'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type': serializer.toJson<String>(type),
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'base': serializer.toJson<String?>(base),
      'data': serializer.toJson<String>(data),
      'state': serializer
          .toJson<String>($RecordsTable.$converterstate.toJson(state)),
    };
  }

  LocalRecord copyWith(
          {String? type,
          String? id,
          String? projectId,
          Value<String?> base = const Value.absent(),
          String? data,
          LocalState? state}) =>
      LocalRecord(
        type: type ?? this.type,
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        base: base.present ? base.value : this.base,
        data: data ?? this.data,
        state: state ?? this.state,
      );
  LocalRecord copyWithCompanion(RecordsCompanion data) {
    return LocalRecord(
      type: data.type.present ? data.type.value : this.type,
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      base: data.base.present ? data.base.value : this.base,
      data: data.data.present ? data.data.value : this.data,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecord(')
          ..write('type: $type, ')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('base: $base, ')
          ..write('data: $data, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(type, id, projectId, base, data, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRecord &&
          other.type == this.type &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.base == this.base &&
          other.data == this.data &&
          other.state == this.state);
}

class RecordsCompanion extends UpdateCompanion<LocalRecord> {
  final Value<String> type;
  final Value<String> id;
  final Value<String> projectId;
  final Value<String?> base;
  final Value<String> data;
  final Value<LocalState> state;
  final Value<int> rowid;
  const RecordsCompanion({
    this.type = const Value.absent(),
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.base = const Value.absent(),
    this.data = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordsCompanion.insert({
    required String type,
    required String id,
    required String projectId,
    this.base = const Value.absent(),
    required String data,
    required LocalState state,
    this.rowid = const Value.absent(),
  })  : type = Value(type),
        id = Value(id),
        projectId = Value(projectId),
        data = Value(data),
        state = Value(state);
  static Insertable<LocalRecord> custom({
    Expression<String>? type,
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? base,
    Expression<String>? data,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (type != null) 'type': type,
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (base != null) 'base': base,
      if (data != null) 'data': data,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordsCompanion copyWith(
      {Value<String>? type,
      Value<String>? id,
      Value<String>? projectId,
      Value<String?>? base,
      Value<String>? data,
      Value<LocalState>? state,
      Value<int>? rowid}) {
    return RecordsCompanion(
      type: type ?? this.type,
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      base: base ?? this.base,
      data: data ?? this.data,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (state.present) {
      map['state'] =
          Variable<String>($RecordsTable.$converterstate.toSql(state.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordsCompanion(')
          ..write('type: $type, ')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('base: $base, ')
          ..write('data: $data, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseRevMeta =
      const VerificationMeta('baseRev');
  @override
  late final GeneratedColumn<int> baseRev = GeneratedColumn<int>(
      'base_rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<String> fileId = GeneratedColumn<String>(
      'file_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileNameMeta =
      const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
      'file_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<OutboxState, String> state =
      GeneratedColumn<String>('state', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('waiting'))
          .withConverter<OutboxState>($OutboxTable.$converterstate);
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _conflictingFieldsMeta =
      const VerificationMeta('conflictingFields');
  @override
  late final GeneratedColumn<String> conflictingFields =
      GeneratedColumn<String>('conflicting_fields', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        position,
        operationId,
        kind,
        type,
        entityId,
        projectId,
        baseRev,
        data,
        createdAt,
        fileId,
        fileName,
        state,
        message,
        conflictingFields
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('base_rev')) {
      context.handle(_baseRevMeta,
          baseRev.isAcceptableOrUnknown(data['base_rev']!, _baseRevMeta));
    } else if (isInserting) {
      context.missing(_baseRevMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta,
          fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    }
    if (data.containsKey('conflicting_fields')) {
      context.handle(
          _conflictingFieldsMeta,
          conflictingFields.isAcceptableOrUnknown(
              data['conflicting_fields']!, _conflictingFieldsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      baseRev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_rev'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_id']),
      fileName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_name']),
      state: $OutboxTable.$converterstate.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!),
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message']),
      conflictingFields: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}conflicting_fields']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxState, String, String> $converterstate =
      const EnumNameConverter<OutboxState>(OutboxState.values);
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int position;
  final String operationId;
  final String kind;
  final String type;
  final String entityId;
  final String projectId;
  final int baseRev;
  final String data;
  final String createdAt;

  /// A photo to upload before the operation itself.
  final String? fileId;
  final String? fileName;
  final OutboxState state;
  final String? message;
  final String? conflictingFields;
  const OutboxEntry(
      {required this.position,
      required this.operationId,
      required this.kind,
      required this.type,
      required this.entityId,
      required this.projectId,
      required this.baseRev,
      required this.data,
      required this.createdAt,
      this.fileId,
      this.fileName,
      required this.state,
      this.message,
      this.conflictingFields});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['operation_id'] = Variable<String>(operationId);
    map['kind'] = Variable<String>(kind);
    map['type'] = Variable<String>(type);
    map['entity_id'] = Variable<String>(entityId);
    map['project_id'] = Variable<String>(projectId);
    map['base_rev'] = Variable<int>(baseRev);
    map['data'] = Variable<String>(data);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || fileId != null) {
      map['file_id'] = Variable<String>(fileId);
    }
    if (!nullToAbsent || fileName != null) {
      map['file_name'] = Variable<String>(fileName);
    }
    {
      map['state'] =
          Variable<String>($OutboxTable.$converterstate.toSql(state));
    }
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    if (!nullToAbsent || conflictingFields != null) {
      map['conflicting_fields'] = Variable<String>(conflictingFields);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      position: Value(position),
      operationId: Value(operationId),
      kind: Value(kind),
      type: Value(type),
      entityId: Value(entityId),
      projectId: Value(projectId),
      baseRev: Value(baseRev),
      data: Value(data),
      createdAt: Value(createdAt),
      fileId:
          fileId == null && nullToAbsent ? const Value.absent() : Value(fileId),
      fileName: fileName == null && nullToAbsent
          ? const Value.absent()
          : Value(fileName),
      state: Value(state),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      conflictingFields: conflictingFields == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictingFields),
    );
  }

  factory OutboxEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      position: serializer.fromJson<int>(json['position']),
      operationId: serializer.fromJson<String>(json['operationId']),
      kind: serializer.fromJson<String>(json['kind']),
      type: serializer.fromJson<String>(json['type']),
      entityId: serializer.fromJson<String>(json['entityId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      baseRev: serializer.fromJson<int>(json['baseRev']),
      data: serializer.fromJson<String>(json['data']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      fileId: serializer.fromJson<String?>(json['fileId']),
      fileName: serializer.fromJson<String?>(json['fileName']),
      state: $OutboxTable.$converterstate
          .fromJson(serializer.fromJson<String>(json['state'])),
      message: serializer.fromJson<String?>(json['message']),
      conflictingFields:
          serializer.fromJson<String?>(json['conflictingFields']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'operationId': serializer.toJson<String>(operationId),
      'kind': serializer.toJson<String>(kind),
      'type': serializer.toJson<String>(type),
      'entityId': serializer.toJson<String>(entityId),
      'projectId': serializer.toJson<String>(projectId),
      'baseRev': serializer.toJson<int>(baseRev),
      'data': serializer.toJson<String>(data),
      'createdAt': serializer.toJson<String>(createdAt),
      'fileId': serializer.toJson<String?>(fileId),
      'fileName': serializer.toJson<String?>(fileName),
      'state':
          serializer.toJson<String>($OutboxTable.$converterstate.toJson(state)),
      'message': serializer.toJson<String?>(message),
      'conflictingFields': serializer.toJson<String?>(conflictingFields),
    };
  }

  OutboxEntry copyWith(
          {int? position,
          String? operationId,
          String? kind,
          String? type,
          String? entityId,
          String? projectId,
          int? baseRev,
          String? data,
          String? createdAt,
          Value<String?> fileId = const Value.absent(),
          Value<String?> fileName = const Value.absent(),
          OutboxState? state,
          Value<String?> message = const Value.absent(),
          Value<String?> conflictingFields = const Value.absent()}) =>
      OutboxEntry(
        position: position ?? this.position,
        operationId: operationId ?? this.operationId,
        kind: kind ?? this.kind,
        type: type ?? this.type,
        entityId: entityId ?? this.entityId,
        projectId: projectId ?? this.projectId,
        baseRev: baseRev ?? this.baseRev,
        data: data ?? this.data,
        createdAt: createdAt ?? this.createdAt,
        fileId: fileId.present ? fileId.value : this.fileId,
        fileName: fileName.present ? fileName.value : this.fileName,
        state: state ?? this.state,
        message: message.present ? message.value : this.message,
        conflictingFields: conflictingFields.present
            ? conflictingFields.value
            : this.conflictingFields,
      );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      position: data.position.present ? data.position.value : this.position,
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      kind: data.kind.present ? data.kind.value : this.kind,
      type: data.type.present ? data.type.value : this.type,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      baseRev: data.baseRev.present ? data.baseRev.value : this.baseRev,
      data: data.data.present ? data.data.value : this.data,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      state: data.state.present ? data.state.value : this.state,
      message: data.message.present ? data.message.value : this.message,
      conflictingFields: data.conflictingFields.present
          ? data.conflictingFields.value
          : this.conflictingFields,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('position: $position, ')
          ..write('operationId: $operationId, ')
          ..write('kind: $kind, ')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('projectId: $projectId, ')
          ..write('baseRev: $baseRev, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileId: $fileId, ')
          ..write('fileName: $fileName, ')
          ..write('state: $state, ')
          ..write('message: $message, ')
          ..write('conflictingFields: $conflictingFields')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      position,
      operationId,
      kind,
      type,
      entityId,
      projectId,
      baseRev,
      data,
      createdAt,
      fileId,
      fileName,
      state,
      message,
      conflictingFields);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.position == this.position &&
          other.operationId == this.operationId &&
          other.kind == this.kind &&
          other.type == this.type &&
          other.entityId == this.entityId &&
          other.projectId == this.projectId &&
          other.baseRev == this.baseRev &&
          other.data == this.data &&
          other.createdAt == this.createdAt &&
          other.fileId == this.fileId &&
          other.fileName == this.fileName &&
          other.state == this.state &&
          other.message == this.message &&
          other.conflictingFields == this.conflictingFields);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> position;
  final Value<String> operationId;
  final Value<String> kind;
  final Value<String> type;
  final Value<String> entityId;
  final Value<String> projectId;
  final Value<int> baseRev;
  final Value<String> data;
  final Value<String> createdAt;
  final Value<String?> fileId;
  final Value<String?> fileName;
  final Value<OutboxState> state;
  final Value<String?> message;
  final Value<String?> conflictingFields;
  const OutboxCompanion({
    this.position = const Value.absent(),
    this.operationId = const Value.absent(),
    this.kind = const Value.absent(),
    this.type = const Value.absent(),
    this.entityId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.baseRev = const Value.absent(),
    this.data = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fileId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.state = const Value.absent(),
    this.message = const Value.absent(),
    this.conflictingFields = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.position = const Value.absent(),
    required String operationId,
    required String kind,
    required String type,
    required String entityId,
    required String projectId,
    required int baseRev,
    required String data,
    required String createdAt,
    this.fileId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.state = const Value.absent(),
    this.message = const Value.absent(),
    this.conflictingFields = const Value.absent(),
  })  : operationId = Value(operationId),
        kind = Value(kind),
        type = Value(type),
        entityId = Value(entityId),
        projectId = Value(projectId),
        baseRev = Value(baseRev),
        data = Value(data),
        createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? position,
    Expression<String>? operationId,
    Expression<String>? kind,
    Expression<String>? type,
    Expression<String>? entityId,
    Expression<String>? projectId,
    Expression<int>? baseRev,
    Expression<String>? data,
    Expression<String>? createdAt,
    Expression<String>? fileId,
    Expression<String>? fileName,
    Expression<String>? state,
    Expression<String>? message,
    Expression<String>? conflictingFields,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (operationId != null) 'operation_id': operationId,
      if (kind != null) 'kind': kind,
      if (type != null) 'type': type,
      if (entityId != null) 'entity_id': entityId,
      if (projectId != null) 'project_id': projectId,
      if (baseRev != null) 'base_rev': baseRev,
      if (data != null) 'data': data,
      if (createdAt != null) 'created_at': createdAt,
      if (fileId != null) 'file_id': fileId,
      if (fileName != null) 'file_name': fileName,
      if (state != null) 'state': state,
      if (message != null) 'message': message,
      if (conflictingFields != null) 'conflicting_fields': conflictingFields,
    });
  }

  OutboxCompanion copyWith(
      {Value<int>? position,
      Value<String>? operationId,
      Value<String>? kind,
      Value<String>? type,
      Value<String>? entityId,
      Value<String>? projectId,
      Value<int>? baseRev,
      Value<String>? data,
      Value<String>? createdAt,
      Value<String?>? fileId,
      Value<String?>? fileName,
      Value<OutboxState>? state,
      Value<String?>? message,
      Value<String?>? conflictingFields}) {
    return OutboxCompanion(
      position: position ?? this.position,
      operationId: operationId ?? this.operationId,
      kind: kind ?? this.kind,
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      projectId: projectId ?? this.projectId,
      baseRev: baseRev ?? this.baseRev,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      fileId: fileId ?? this.fileId,
      fileName: fileName ?? this.fileName,
      state: state ?? this.state,
      message: message ?? this.message,
      conflictingFields: conflictingFields ?? this.conflictingFields,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (baseRev.present) {
      map['base_rev'] = Variable<int>(baseRev.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<String>(fileId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (state.present) {
      map['state'] =
          Variable<String>($OutboxTable.$converterstate.toSql(state.value));
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (conflictingFields.present) {
      map['conflicting_fields'] = Variable<String>(conflictingFields.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('position: $position, ')
          ..write('operationId: $operationId, ')
          ..write('kind: $kind, ')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('projectId: $projectId, ')
          ..write('baseRev: $baseRev, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileId: $fileId, ')
          ..write('fileName: $fileName, ')
          ..write('state: $state, ')
          ..write('message: $message, ')
          ..write('conflictingFields: $conflictingFields')
          ..write(')'))
        .toString();
  }
}

class $SiteCursorsTable extends SiteCursors
    with TableInfo<$SiteCursorsTable, SiteCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SiteCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [projectId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'site_cursors';
  @override
  VerificationContext validateIntegrity(Insertable<SiteCursor> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {projectId};
  @override
  SiteCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SiteCursor(
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
    );
  }

  @override
  $SiteCursorsTable createAlias(String alias) {
    return $SiteCursorsTable(attachedDatabase, alias);
  }
}

class SiteCursor extends DataClass implements Insertable<SiteCursor> {
  final String projectId;
  final int position;
  const SiteCursor({required this.projectId, required this.position});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project_id'] = Variable<String>(projectId);
    map['position'] = Variable<int>(position);
    return map;
  }

  SiteCursorsCompanion toCompanion(bool nullToAbsent) {
    return SiteCursorsCompanion(
      projectId: Value(projectId),
      position: Value(position),
    );
  }

  factory SiteCursor.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SiteCursor(
      projectId: serializer.fromJson<String>(json['projectId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'projectId': serializer.toJson<String>(projectId),
      'position': serializer.toJson<int>(position),
    };
  }

  SiteCursor copyWith({String? projectId, int? position}) => SiteCursor(
        projectId: projectId ?? this.projectId,
        position: position ?? this.position,
      );
  SiteCursor copyWithCompanion(SiteCursorsCompanion data) {
    return SiteCursor(
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SiteCursor(')
          ..write('projectId: $projectId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(projectId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SiteCursor &&
          other.projectId == this.projectId &&
          other.position == this.position);
}

class SiteCursorsCompanion extends UpdateCompanion<SiteCursor> {
  final Value<String> projectId;
  final Value<int> position;
  final Value<int> rowid;
  const SiteCursorsCompanion({
    this.projectId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SiteCursorsCompanion.insert({
    required String projectId,
    required int position,
    this.rowid = const Value.absent(),
  })  : projectId = Value(projectId),
        position = Value(position);
  static Insertable<SiteCursor> custom({
    Expression<String>? projectId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (projectId != null) 'project_id': projectId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SiteCursorsCompanion copyWith(
      {Value<String>? projectId, Value<int>? position, Value<int>? rowid}) {
    return SiteCursorsCompanion(
      projectId: projectId ?? this.projectId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SiteCursorsCompanion(')
          ..write('projectId: $projectId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoticesTable extends Notices with TableInfo<$NoticesTable, Notice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<String> readAt = GeneratedColumn<String>(
      'read_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, projectId, entityType, entityId, title, body, createdAt, readAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notices';
  @override
  VerificationContext validateIntegrity(Insertable<Notice> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta,
          readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Notice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notice(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      readAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}read_at']),
    );
  }

  @override
  $NoticesTable createAlias(String alias) {
    return $NoticesTable(attachedDatabase, alias);
  }
}

class Notice extends DataClass implements Insertable<Notice> {
  final String id;
  final String projectId;
  final String entityType;
  final String entityId;
  final String title;
  final String body;
  final String createdAt;
  final String? readAt;
  const Notice(
      {required this.id,
      required this.projectId,
      required this.entityType,
      required this.entityId,
      required this.title,
      required this.body,
      required this.createdAt,
      this.readAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<String>(readAt);
    }
    return map;
  }

  NoticesCompanion toCompanion(bool nullToAbsent) {
    return NoticesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      title: Value(title),
      body: Value(body),
      createdAt: Value(createdAt),
      readAt:
          readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
    );
  }

  factory Notice.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notice(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      readAt: serializer.fromJson<String?>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<String>(createdAt),
      'readAt': serializer.toJson<String?>(readAt),
    };
  }

  Notice copyWith(
          {String? id,
          String? projectId,
          String? entityType,
          String? entityId,
          String? title,
          String? body,
          String? createdAt,
          Value<String?> readAt = const Value.absent()}) =>
      Notice(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        title: title ?? this.title,
        body: body ?? this.body,
        createdAt: createdAt ?? this.createdAt,
        readAt: readAt.present ? readAt.value : this.readAt,
      );
  Notice copyWithCompanion(NoticesCompanion data) {
    return Notice(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notice(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, projectId, entityType, entityId, title, body, createdAt, readAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notice &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.title == this.title &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.readAt == this.readAt);
}

class NoticesCompanion extends UpdateCompanion<Notice> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> createdAt;
  final Value<String?> readAt;
  final Value<int> rowid;
  const NoticesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoticesCompanion.insert({
    required String id,
    required String projectId,
    required String entityType,
    required String entityId,
    required String title,
    required String body,
    required String createdAt,
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        title = Value(title),
        body = Value(body),
        createdAt = Value(createdAt);
  static Insertable<Notice> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? createdAt,
    Expression<String>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoticesCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? title,
      Value<String>? body,
      Value<String>? createdAt,
      Value<String?>? readAt,
      Value<int>? rowid}) {
    return NoticesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<String>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoticesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  late final $RecordsTable records = $RecordsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SiteCursorsTable siteCursors = $SiteCursorsTable(this);
  late final $NoticesTable notices = $NoticesTable(this);
  late final Index recordsProject = Index('records_project',
      'CREATE INDEX records_project ON records (project_id, type)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [records, outbox, siteCursors, notices, recordsProject];
}
