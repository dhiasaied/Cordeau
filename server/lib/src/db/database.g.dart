// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _companyMeta =
      const VerificationMeta('company');
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
      'company', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _passwordHashMeta =
      const VerificationMeta('passwordHash');
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
      'password_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, email, name, company, phone, passwordHash, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<UserRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('company')) {
      context.handle(_companyMeta,
          company.isAcceptableOrUnknown(data['company']!, _companyMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('password_hash')) {
      context.handle(
          _passwordHashMeta,
          passwordHash.isAcceptableOrUnknown(
              data['password_hash']!, _passwordHashMeta));
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      company: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}company'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      passwordHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}password_hash'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String id;
  final String email;
  final String name;
  final String company;
  final String phone;
  final String passwordHash;
  final String createdAt;
  const UserRow(
      {required this.id,
      required this.email,
      required this.name,
      required this.company,
      required this.phone,
      required this.passwordHash,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['name'] = Variable<String>(name);
    map['company'] = Variable<String>(company);
    map['phone'] = Variable<String>(phone);
    map['password_hash'] = Variable<String>(passwordHash);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      email: Value(email),
      name: Value(name),
      company: Value(company),
      phone: Value(phone),
      passwordHash: Value(passwordHash),
      createdAt: Value(createdAt),
    );
  }

  factory UserRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      name: serializer.fromJson<String>(json['name']),
      company: serializer.fromJson<String>(json['company']),
      phone: serializer.fromJson<String>(json['phone']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'name': serializer.toJson<String>(name),
      'company': serializer.toJson<String>(company),
      'phone': serializer.toJson<String>(phone),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  UserRow copyWith(
          {String? id,
          String? email,
          String? name,
          String? company,
          String? phone,
          String? passwordHash,
          String? createdAt}) =>
      UserRow(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        company: company ?? this.company,
        phone: phone ?? this.phone,
        passwordHash: passwordHash ?? this.passwordHash,
        createdAt: createdAt ?? this.createdAt,
      );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      name: data.name.present ? data.name.value : this.name,
      company: data.company.present ? data.company.value : this.company,
      phone: data.phone.present ? data.phone.value : this.phone,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('name: $name, ')
          ..write('company: $company, ')
          ..write('phone: $phone, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, email, name, company, phone, passwordHash, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.email == this.email &&
          other.name == this.name &&
          other.company == this.company &&
          other.phone == this.phone &&
          other.passwordHash == this.passwordHash &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> name;
  final Value<String> company;
  final Value<String> phone;
  final Value<String> passwordHash;
  final Value<String> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.name = const Value.absent(),
    this.company = const Value.absent(),
    this.phone = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String email,
    required String name,
    this.company = const Value.absent(),
    this.phone = const Value.absent(),
    required String passwordHash,
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        email = Value(email),
        name = Value(name),
        passwordHash = Value(passwordHash),
        createdAt = Value(createdAt);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? name,
    Expression<String>? company,
    Expression<String>? phone,
    Expression<String>? passwordHash,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
      if (company != null) 'company': company,
      if (phone != null) 'phone': phone,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? id,
      Value<String>? email,
      Value<String>? name,
      Value<String>? company,
      Value<String>? phone,
      Value<String>? passwordHash,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return UsersCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      company: company ?? this.company,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('name: $name, ')
          ..write('company: $company, ')
          ..write('phone: $phone, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accessHashMeta =
      const VerificationMeta('accessHash');
  @override
  late final GeneratedColumn<String> accessHash = GeneratedColumn<String>(
      'access_hash', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _accessExpiresAtMeta =
      const VerificationMeta('accessExpiresAt');
  @override
  late final GeneratedColumn<String> accessExpiresAt = GeneratedColumn<String>(
      'access_expires_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _refreshHashMeta =
      const VerificationMeta('refreshHash');
  @override
  late final GeneratedColumn<String> refreshHash = GeneratedColumn<String>(
      'refresh_hash', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _previousRefreshHashMeta =
      const VerificationMeta('previousRefreshHash');
  @override
  late final GeneratedColumn<String> previousRefreshHash =
      GeneratedColumn<String>('previous_refresh_hash', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _refreshExpiresAtMeta =
      const VerificationMeta('refreshExpiresAt');
  @override
  late final GeneratedColumn<String> refreshExpiresAt = GeneratedColumn<String>(
      'refresh_expires_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        deviceId,
        accessHash,
        accessExpiresAt,
        refreshHash,
        previousRefreshHash,
        refreshExpiresAt,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<SessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('access_hash')) {
      context.handle(
          _accessHashMeta,
          accessHash.isAcceptableOrUnknown(
              data['access_hash']!, _accessHashMeta));
    } else if (isInserting) {
      context.missing(_accessHashMeta);
    }
    if (data.containsKey('access_expires_at')) {
      context.handle(
          _accessExpiresAtMeta,
          accessExpiresAt.isAcceptableOrUnknown(
              data['access_expires_at']!, _accessExpiresAtMeta));
    } else if (isInserting) {
      context.missing(_accessExpiresAtMeta);
    }
    if (data.containsKey('refresh_hash')) {
      context.handle(
          _refreshHashMeta,
          refreshHash.isAcceptableOrUnknown(
              data['refresh_hash']!, _refreshHashMeta));
    } else if (isInserting) {
      context.missing(_refreshHashMeta);
    }
    if (data.containsKey('previous_refresh_hash')) {
      context.handle(
          _previousRefreshHashMeta,
          previousRefreshHash.isAcceptableOrUnknown(
              data['previous_refresh_hash']!, _previousRefreshHashMeta));
    }
    if (data.containsKey('refresh_expires_at')) {
      context.handle(
          _refreshExpiresAtMeta,
          refreshExpiresAt.isAcceptableOrUnknown(
              data['refresh_expires_at']!, _refreshExpiresAtMeta));
    } else if (isInserting) {
      context.missing(_refreshExpiresAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      accessHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}access_hash'])!,
      accessExpiresAt: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}access_expires_at'])!,
      refreshHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}refresh_hash'])!,
      previousRefreshHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}previous_refresh_hash']),
      refreshExpiresAt: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}refresh_expires_at'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;
  final String userId;
  final String deviceId;
  final String accessHash;
  final String accessExpiresAt;
  final String refreshHash;

  /// The refresh token used just before; seeing it again means it was copied.
  final String? previousRefreshHash;
  final String refreshExpiresAt;
  final String createdAt;
  const SessionRow(
      {required this.id,
      required this.userId,
      required this.deviceId,
      required this.accessHash,
      required this.accessExpiresAt,
      required this.refreshHash,
      this.previousRefreshHash,
      required this.refreshExpiresAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['device_id'] = Variable<String>(deviceId);
    map['access_hash'] = Variable<String>(accessHash);
    map['access_expires_at'] = Variable<String>(accessExpiresAt);
    map['refresh_hash'] = Variable<String>(refreshHash);
    if (!nullToAbsent || previousRefreshHash != null) {
      map['previous_refresh_hash'] = Variable<String>(previousRefreshHash);
    }
    map['refresh_expires_at'] = Variable<String>(refreshExpiresAt);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      userId: Value(userId),
      deviceId: Value(deviceId),
      accessHash: Value(accessHash),
      accessExpiresAt: Value(accessExpiresAt),
      refreshHash: Value(refreshHash),
      previousRefreshHash: previousRefreshHash == null && nullToAbsent
          ? const Value.absent()
          : Value(previousRefreshHash),
      refreshExpiresAt: Value(refreshExpiresAt),
      createdAt: Value(createdAt),
    );
  }

  factory SessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      accessHash: serializer.fromJson<String>(json['accessHash']),
      accessExpiresAt: serializer.fromJson<String>(json['accessExpiresAt']),
      refreshHash: serializer.fromJson<String>(json['refreshHash']),
      previousRefreshHash:
          serializer.fromJson<String?>(json['previousRefreshHash']),
      refreshExpiresAt: serializer.fromJson<String>(json['refreshExpiresAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'deviceId': serializer.toJson<String>(deviceId),
      'accessHash': serializer.toJson<String>(accessHash),
      'accessExpiresAt': serializer.toJson<String>(accessExpiresAt),
      'refreshHash': serializer.toJson<String>(refreshHash),
      'previousRefreshHash': serializer.toJson<String?>(previousRefreshHash),
      'refreshExpiresAt': serializer.toJson<String>(refreshExpiresAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  SessionRow copyWith(
          {String? id,
          String? userId,
          String? deviceId,
          String? accessHash,
          String? accessExpiresAt,
          String? refreshHash,
          Value<String?> previousRefreshHash = const Value.absent(),
          String? refreshExpiresAt,
          String? createdAt}) =>
      SessionRow(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        deviceId: deviceId ?? this.deviceId,
        accessHash: accessHash ?? this.accessHash,
        accessExpiresAt: accessExpiresAt ?? this.accessExpiresAt,
        refreshHash: refreshHash ?? this.refreshHash,
        previousRefreshHash: previousRefreshHash.present
            ? previousRefreshHash.value
            : this.previousRefreshHash,
        refreshExpiresAt: refreshExpiresAt ?? this.refreshExpiresAt,
        createdAt: createdAt ?? this.createdAt,
      );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      accessHash:
          data.accessHash.present ? data.accessHash.value : this.accessHash,
      accessExpiresAt: data.accessExpiresAt.present
          ? data.accessExpiresAt.value
          : this.accessExpiresAt,
      refreshHash:
          data.refreshHash.present ? data.refreshHash.value : this.refreshHash,
      previousRefreshHash: data.previousRefreshHash.present
          ? data.previousRefreshHash.value
          : this.previousRefreshHash,
      refreshExpiresAt: data.refreshExpiresAt.present
          ? data.refreshExpiresAt.value
          : this.refreshExpiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('accessHash: $accessHash, ')
          ..write('accessExpiresAt: $accessExpiresAt, ')
          ..write('refreshHash: $refreshHash, ')
          ..write('previousRefreshHash: $previousRefreshHash, ')
          ..write('refreshExpiresAt: $refreshExpiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      deviceId,
      accessHash,
      accessExpiresAt,
      refreshHash,
      previousRefreshHash,
      refreshExpiresAt,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.deviceId == this.deviceId &&
          other.accessHash == this.accessHash &&
          other.accessExpiresAt == this.accessExpiresAt &&
          other.refreshHash == this.refreshHash &&
          other.previousRefreshHash == this.previousRefreshHash &&
          other.refreshExpiresAt == this.refreshExpiresAt &&
          other.createdAt == this.createdAt);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> deviceId;
  final Value<String> accessHash;
  final Value<String> accessExpiresAt;
  final Value<String> refreshHash;
  final Value<String?> previousRefreshHash;
  final Value<String> refreshExpiresAt;
  final Value<String> createdAt;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.accessHash = const Value.absent(),
    this.accessExpiresAt = const Value.absent(),
    this.refreshHash = const Value.absent(),
    this.previousRefreshHash = const Value.absent(),
    this.refreshExpiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required String userId,
    required String deviceId,
    required String accessHash,
    required String accessExpiresAt,
    required String refreshHash,
    this.previousRefreshHash = const Value.absent(),
    required String refreshExpiresAt,
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        deviceId = Value(deviceId),
        accessHash = Value(accessHash),
        accessExpiresAt = Value(accessExpiresAt),
        refreshHash = Value(refreshHash),
        refreshExpiresAt = Value(refreshExpiresAt),
        createdAt = Value(createdAt);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? deviceId,
    Expression<String>? accessHash,
    Expression<String>? accessExpiresAt,
    Expression<String>? refreshHash,
    Expression<String>? previousRefreshHash,
    Expression<String>? refreshExpiresAt,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (deviceId != null) 'device_id': deviceId,
      if (accessHash != null) 'access_hash': accessHash,
      if (accessExpiresAt != null) 'access_expires_at': accessExpiresAt,
      if (refreshHash != null) 'refresh_hash': refreshHash,
      if (previousRefreshHash != null)
        'previous_refresh_hash': previousRefreshHash,
      if (refreshExpiresAt != null) 'refresh_expires_at': refreshExpiresAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? deviceId,
      Value<String>? accessHash,
      Value<String>? accessExpiresAt,
      Value<String>? refreshHash,
      Value<String?>? previousRefreshHash,
      Value<String>? refreshExpiresAt,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return SessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      deviceId: deviceId ?? this.deviceId,
      accessHash: accessHash ?? this.accessHash,
      accessExpiresAt: accessExpiresAt ?? this.accessExpiresAt,
      refreshHash: refreshHash ?? this.refreshHash,
      previousRefreshHash: previousRefreshHash ?? this.previousRefreshHash,
      refreshExpiresAt: refreshExpiresAt ?? this.refreshExpiresAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (accessHash.present) {
      map['access_hash'] = Variable<String>(accessHash.value);
    }
    if (accessExpiresAt.present) {
      map['access_expires_at'] = Variable<String>(accessExpiresAt.value);
    }
    if (refreshHash.present) {
      map['refresh_hash'] = Variable<String>(refreshHash.value);
    }
    if (previousRefreshHash.present) {
      map['previous_refresh_hash'] =
          Variable<String>(previousRefreshHash.value);
    }
    if (refreshExpiresAt.present) {
      map['refresh_expires_at'] = Variable<String>(refreshExpiresAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('accessHash: $accessHash, ')
          ..write('accessExpiresAt: $accessExpiresAt, ')
          ..write('refreshHash: $refreshHash, ')
          ..write('previousRefreshHash: $previousRefreshHash, ')
          ..write('refreshExpiresAt: $refreshExpiresAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects
    with TableInfo<$ProjectsTable, ProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _referenceMeta =
      const VerificationMeta('reference');
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
      'reference', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastSeqMeta =
      const VerificationMeta('lastSeq');
  @override
  late final GeneratedColumn<int> lastSeq = GeneratedColumn<int>(
      'last_seq', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        reference,
        address,
        description,
        startDate,
        endDate,
        status,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        lastSeq
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(Insertable<ProjectRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(_referenceMeta,
          reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('last_seq')) {
      context.handle(_lastSeqMeta,
          lastSeq.isAcceptableOrUnknown(data['last_seq']!, _lastSeqMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      reference: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference'])!,
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date']),
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      lastSeq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_seq'])!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class ProjectRow extends DataClass implements Insertable<ProjectRow> {
  final String id;
  final String name;
  final String reference;
  final String address;
  final String description;
  final String? startDate;
  final String? endDate;
  final String status;
  final String createdBy;
  final String createdAt;
  final String updatedAt;
  final int rev;
  final int seq;
  final String? deletedAt;

  /// Last value given to `seq` on this site.
  final int lastSeq;
  const ProjectRow(
      {required this.id,
      required this.name,
      required this.reference,
      required this.address,
      required this.description,
      this.startDate,
      this.endDate,
      required this.status,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.lastSeq});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['reference'] = Variable<String>(reference);
    map['address'] = Variable<String>(address);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['status'] = Variable<String>(status);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['last_seq'] = Variable<int>(lastSeq);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      reference: Value(reference),
      address: Value(address),
      description: Value(description),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      status: Value(status),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      lastSeq: Value(lastSeq),
    );
  }

  factory ProjectRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      reference: serializer.fromJson<String>(json['reference']),
      address: serializer.fromJson<String>(json['address']),
      description: serializer.fromJson<String>(json['description']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      status: serializer.fromJson<String>(json['status']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      lastSeq: serializer.fromJson<int>(json['lastSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'reference': serializer.toJson<String>(reference),
      'address': serializer.toJson<String>(address),
      'description': serializer.toJson<String>(description),
      'startDate': serializer.toJson<String?>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'status': serializer.toJson<String>(status),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'lastSeq': serializer.toJson<int>(lastSeq),
    };
  }

  ProjectRow copyWith(
          {String? id,
          String? name,
          String? reference,
          String? address,
          String? description,
          Value<String?> startDate = const Value.absent(),
          Value<String?> endDate = const Value.absent(),
          String? status,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          int? lastSeq}) =>
      ProjectRow(
        id: id ?? this.id,
        name: name ?? this.name,
        reference: reference ?? this.reference,
        address: address ?? this.address,
        description: description ?? this.description,
        startDate: startDate.present ? startDate.value : this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        status: status ?? this.status,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        lastSeq: lastSeq ?? this.lastSeq,
      );
  ProjectRow copyWithCompanion(ProjectsCompanion data) {
    return ProjectRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      reference: data.reference.present ? data.reference.value : this.reference,
      address: data.address.present ? data.address.value : this.address,
      description:
          data.description.present ? data.description.value : this.description,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      status: data.status.present ? data.status.value : this.status,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      lastSeq: data.lastSeq.present ? data.lastSeq.value : this.lastSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('reference: $reference, ')
          ..write('address: $address, ')
          ..write('description: $description, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('lastSeq: $lastSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      reference,
      address,
      description,
      startDate,
      endDate,
      status,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      lastSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.reference == this.reference &&
          other.address == this.address &&
          other.description == this.description &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.status == this.status &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.lastSeq == this.lastSeq);
}

class ProjectsCompanion extends UpdateCompanion<ProjectRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> reference;
  final Value<String> address;
  final Value<String> description;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<String> status;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<int> lastSeq;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.reference = const Value.absent(),
    this.address = const Value.absent(),
    this.description = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String name,
    this.reference = const Value.absent(),
    this.address = const Value.absent(),
    this.description = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    required String status,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        status = Value(status),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq);
  static Insertable<ProjectRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? reference,
    Expression<String>? address,
    Expression<String>? description,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? status,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<int>? lastSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (reference != null) 'reference': reference,
      if (address != null) 'address': address,
      if (description != null) 'description': description,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (lastSeq != null) 'last_seq': lastSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? reference,
      Value<String>? address,
      Value<String>? description,
      Value<String?>? startDate,
      Value<String?>? endDate,
      Value<String>? status,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<int>? lastSeq,
      Value<int>? rowid}) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      reference: reference ?? this.reference,
      address: address ?? this.address,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      lastSeq: lastSeq ?? this.lastSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (lastSeq.present) {
      map['last_seq'] = Variable<int>(lastSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('reference: $reference, ')
          ..write('address: $address, ')
          ..write('description: $description, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembersTable extends Members with TableInfo<$MembersTable, MemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lotMeta = const VerificationMeta('lot');
  @override
  late final GeneratedColumn<String> lot = GeneratedColumn<String>(
      'lot', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        userId,
        role,
        lot
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(Insertable<MemberRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('lot')) {
      context.handle(
          _lotMeta, lot.isAcceptableOrUnknown(data['lot']!, _lotMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {projectId, userId},
      ];
  @override
  MemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      lot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lot'])!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class MemberRow extends DataClass implements Insertable<MemberRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String userId;
  final String role;
  final String lot;
  const MemberRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.userId,
      required this.role,
      required this.lot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['lot'] = Variable<String>(lot);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      userId: Value(userId),
      role: Value(role),
      lot: Value(lot),
    );
  }

  factory MemberRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      lot: serializer.fromJson<String>(json['lot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'lot': serializer.toJson<String>(lot),
    };
  }

  MemberRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? userId,
          String? role,
          String? lot}) =>
      MemberRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        lot: lot ?? this.lot,
      );
  MemberRow copyWithCompanion(MembersCompanion data) {
    return MemberRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      lot: data.lot.present ? data.lot.value : this.lot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('lot: $lot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, createdBy, createdAt,
      updatedAt, rev, seq, deletedAt, userId, role, lot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.lot == this.lot);
}

class MembersCompanion extends UpdateCompanion<MemberRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> userId;
  final Value<String> role;
  final Value<String> lot;
  final Value<int> rowid;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.lot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String userId,
    required String role,
    this.lot = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        userId = Value(userId),
        role = Value(role);
  static Insertable<MemberRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<String>? lot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (lot != null) 'lot': lot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? userId,
      Value<String>? role,
      Value<String>? lot,
      Value<int>? rowid}) {
    return MembersCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      lot: lot ?? this.lot,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (lot.present) {
      map['lot'] = Variable<String>(lot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('lot: $lot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvitationsTable extends Invitations
    with TableInfo<$InvitationsTable, InvitationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvitationsTable(this.attachedDatabase, [this._alias]);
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
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lotMeta = const VerificationMeta('lot');
  @override
  late final GeneratedColumn<String> lot = GeneratedColumn<String>(
      'lot', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _codeHashMeta =
      const VerificationMeta('codeHash');
  @override
  late final GeneratedColumn<String> codeHash = GeneratedColumn<String>(
      'code_hash', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<String> expiresAt = GeneratedColumn<String>(
      'expires_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _acceptedAtMeta =
      const VerificationMeta('acceptedAt');
  @override
  late final GeneratedColumn<String> acceptedAt = GeneratedColumn<String>(
      'accepted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        email,
        role,
        lot,
        codeHash,
        createdBy,
        createdAt,
        expiresAt,
        acceptedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invitations';
  @override
  VerificationContext validateIntegrity(Insertable<InvitationRow> instance,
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
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('lot')) {
      context.handle(
          _lotMeta, lot.isAcceptableOrUnknown(data['lot']!, _lotMeta));
    }
    if (data.containsKey('code_hash')) {
      context.handle(_codeHashMeta,
          codeHash.isAcceptableOrUnknown(data['code_hash']!, _codeHashMeta));
    } else if (isInserting) {
      context.missing(_codeHashMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
          _acceptedAtMeta,
          acceptedAt.isAcceptableOrUnknown(
              data['accepted_at']!, _acceptedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvitationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvitationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      lot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lot'])!,
      codeHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code_hash'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expires_at'])!,
      acceptedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accepted_at']),
    );
  }

  @override
  $InvitationsTable createAlias(String alias) {
    return $InvitationsTable(attachedDatabase, alias);
  }
}

class InvitationRow extends DataClass implements Insertable<InvitationRow> {
  final String id;
  final String projectId;
  final String email;
  final String role;
  final String lot;
  final String codeHash;
  final String createdBy;
  final String createdAt;
  final String expiresAt;
  final String? acceptedAt;
  const InvitationRow(
      {required this.id,
      required this.projectId,
      required this.email,
      required this.role,
      required this.lot,
      required this.codeHash,
      required this.createdBy,
      required this.createdAt,
      required this.expiresAt,
      this.acceptedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['email'] = Variable<String>(email);
    map['role'] = Variable<String>(role);
    map['lot'] = Variable<String>(lot);
    map['code_hash'] = Variable<String>(codeHash);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['expires_at'] = Variable<String>(expiresAt);
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<String>(acceptedAt);
    }
    return map;
  }

  InvitationsCompanion toCompanion(bool nullToAbsent) {
    return InvitationsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      email: Value(email),
      role: Value(role),
      lot: Value(lot),
      codeHash: Value(codeHash),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
    );
  }

  factory InvitationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvitationRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      email: serializer.fromJson<String>(json['email']),
      role: serializer.fromJson<String>(json['role']),
      lot: serializer.fromJson<String>(json['lot']),
      codeHash: serializer.fromJson<String>(json['codeHash']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      expiresAt: serializer.fromJson<String>(json['expiresAt']),
      acceptedAt: serializer.fromJson<String?>(json['acceptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'email': serializer.toJson<String>(email),
      'role': serializer.toJson<String>(role),
      'lot': serializer.toJson<String>(lot),
      'codeHash': serializer.toJson<String>(codeHash),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'expiresAt': serializer.toJson<String>(expiresAt),
      'acceptedAt': serializer.toJson<String?>(acceptedAt),
    };
  }

  InvitationRow copyWith(
          {String? id,
          String? projectId,
          String? email,
          String? role,
          String? lot,
          String? codeHash,
          String? createdBy,
          String? createdAt,
          String? expiresAt,
          Value<String?> acceptedAt = const Value.absent()}) =>
      InvitationRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        email: email ?? this.email,
        role: role ?? this.role,
        lot: lot ?? this.lot,
        codeHash: codeHash ?? this.codeHash,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
      );
  InvitationRow copyWithCompanion(InvitationsCompanion data) {
    return InvitationRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      email: data.email.present ? data.email.value : this.email,
      role: data.role.present ? data.role.value : this.role,
      lot: data.lot.present ? data.lot.value : this.lot,
      codeHash: data.codeHash.present ? data.codeHash.value : this.codeHash,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      acceptedAt:
          data.acceptedAt.present ? data.acceptedAt.value : this.acceptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvitationRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('lot: $lot, ')
          ..write('codeHash: $codeHash, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('acceptedAt: $acceptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, email, role, lot, codeHash,
      createdBy, createdAt, expiresAt, acceptedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvitationRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.email == this.email &&
          other.role == this.role &&
          other.lot == this.lot &&
          other.codeHash == this.codeHash &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.acceptedAt == this.acceptedAt);
}

class InvitationsCompanion extends UpdateCompanion<InvitationRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> email;
  final Value<String> role;
  final Value<String> lot;
  final Value<String> codeHash;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> expiresAt;
  final Value<String?> acceptedAt;
  final Value<int> rowid;
  const InvitationsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.email = const Value.absent(),
    this.role = const Value.absent(),
    this.lot = const Value.absent(),
    this.codeHash = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvitationsCompanion.insert({
    required String id,
    required String projectId,
    required String email,
    required String role,
    this.lot = const Value.absent(),
    required String codeHash,
    required String createdBy,
    required String createdAt,
    required String expiresAt,
    this.acceptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        email = Value(email),
        role = Value(role),
        codeHash = Value(codeHash),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        expiresAt = Value(expiresAt);
  static Insertable<InvitationRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? email,
    Expression<String>? role,
    Expression<String>? lot,
    Expression<String>? codeHash,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? expiresAt,
    Expression<String>? acceptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (email != null) 'email': email,
      if (role != null) 'role': role,
      if (lot != null) 'lot': lot,
      if (codeHash != null) 'code_hash': codeHash,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvitationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? email,
      Value<String>? role,
      Value<String>? lot,
      Value<String>? codeHash,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? expiresAt,
      Value<String?>? acceptedAt,
      Value<int>? rowid}) {
    return InvitationsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      email: email ?? this.email,
      role: role ?? this.role,
      lot: lot ?? this.lot,
      codeHash: codeHash ?? this.codeHash,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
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
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (lot.present) {
      map['lot'] = Variable<String>(lot.value);
    }
    if (codeHash.present) {
      map['code_hash'] = Variable<String>(codeHash.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<String>(expiresAt.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<String>(acceptedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvitationsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('lot: $lot, ')
          ..write('codeHash: $codeHash, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lotMeta = const VerificationMeta('lot');
  @override
  late final GeneratedColumn<String> lot = GeneratedColumn<String>(
      'lot', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
      'zone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _assigneeIdMeta =
      const VerificationMeta('assigneeId');
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
      'assignee_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
      'priority', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _progressMeta =
      const VerificationMeta('progress');
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
      'progress', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints:
          'NOT NULL DEFAULT 0 CHECK (progress BETWEEN 0 AND 100)',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _blockedReasonMeta =
      const VerificationMeta('blockedReason');
  @override
  late final GeneratedColumn<String> blockedReason = GeneratedColumn<String>(
      'blocked_reason', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        title,
        description,
        lot,
        zone,
        assigneeId,
        priority,
        dueDate,
        status,
        progress,
        blockedReason
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(Insertable<TaskRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('lot')) {
      context.handle(
          _lotMeta, lot.isAcceptableOrUnknown(data['lot']!, _lotMeta));
    }
    if (data.containsKey('zone')) {
      context.handle(
          _zoneMeta, zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta));
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
          _assigneeIdMeta,
          assigneeId.isAcceptableOrUnknown(
              data['assignee_id']!, _assigneeIdMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta,
          progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    }
    if (data.containsKey('blocked_reason')) {
      context.handle(
          _blockedReasonMeta,
          blockedReason.isAcceptableOrUnknown(
              data['blocked_reason']!, _blockedReasonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      lot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lot'])!,
      zone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}zone'])!,
      assigneeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assignee_id']),
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}priority'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      progress: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}progress'])!,
      blockedReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}blocked_reason'])!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String title;
  final String description;
  final String lot;
  final String zone;
  final String? assigneeId;
  final String priority;
  final String? dueDate;
  final String status;
  final int progress;
  final String blockedReason;
  const TaskRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.title,
      required this.description,
      required this.lot,
      required this.zone,
      this.assigneeId,
      required this.priority,
      this.dueDate,
      required this.status,
      required this.progress,
      required this.blockedReason});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['lot'] = Variable<String>(lot);
    map['zone'] = Variable<String>(zone);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<int>(progress);
    map['blocked_reason'] = Variable<String>(blockedReason);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      title: Value(title),
      description: Value(description),
      lot: Value(lot),
      zone: Value(zone),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      priority: Value(priority),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      status: Value(status),
      progress: Value(progress),
      blockedReason: Value(blockedReason),
    );
  }

  factory TaskRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      lot: serializer.fromJson<String>(json['lot']),
      zone: serializer.fromJson<String>(json['zone']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      priority: serializer.fromJson<String>(json['priority']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<int>(json['progress']),
      blockedReason: serializer.fromJson<String>(json['blockedReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'lot': serializer.toJson<String>(lot),
      'zone': serializer.toJson<String>(zone),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'priority': serializer.toJson<String>(priority),
      'dueDate': serializer.toJson<String?>(dueDate),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<int>(progress),
      'blockedReason': serializer.toJson<String>(blockedReason),
    };
  }

  TaskRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? title,
          String? description,
          String? lot,
          String? zone,
          Value<String?> assigneeId = const Value.absent(),
          String? priority,
          Value<String?> dueDate = const Value.absent(),
          String? status,
          int? progress,
          String? blockedReason}) =>
      TaskRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        title: title ?? this.title,
        description: description ?? this.description,
        lot: lot ?? this.lot,
        zone: zone ?? this.zone,
        assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
        priority: priority ?? this.priority,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        blockedReason: blockedReason ?? this.blockedReason,
      );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      lot: data.lot.present ? data.lot.value : this.lot,
      zone: data.zone.present ? data.zone.value : this.zone,
      assigneeId:
          data.assigneeId.present ? data.assigneeId.value : this.assigneeId,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      blockedReason: data.blockedReason.present
          ? data.blockedReason.value
          : this.blockedReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('lot: $lot, ')
          ..write('zone: $zone, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('blockedReason: $blockedReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      title,
      description,
      lot,
      zone,
      assigneeId,
      priority,
      dueDate,
      status,
      progress,
      blockedReason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.title == this.title &&
          other.description == this.description &&
          other.lot == this.lot &&
          other.zone == this.zone &&
          other.assigneeId == this.assigneeId &&
          other.priority == this.priority &&
          other.dueDate == this.dueDate &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.blockedReason == this.blockedReason);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> title;
  final Value<String> description;
  final Value<String> lot;
  final Value<String> zone;
  final Value<String?> assigneeId;
  final Value<String> priority;
  final Value<String?> dueDate;
  final Value<String> status;
  final Value<int> progress;
  final Value<String> blockedReason;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.lot = const Value.absent(),
    this.zone = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.blockedReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.lot = const Value.absent(),
    this.zone = const Value.absent(),
    this.assigneeId = const Value.absent(),
    required String priority,
    this.dueDate = const Value.absent(),
    required String status,
    this.progress = const Value.absent(),
    this.blockedReason = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        title = Value(title),
        priority = Value(priority),
        status = Value(status);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? lot,
    Expression<String>? zone,
    Expression<String>? assigneeId,
    Expression<String>? priority,
    Expression<String>? dueDate,
    Expression<String>? status,
    Expression<int>? progress,
    Expression<String>? blockedReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (lot != null) 'lot': lot,
      if (zone != null) 'zone': zone,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (priority != null) 'priority': priority,
      if (dueDate != null) 'due_date': dueDate,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (blockedReason != null) 'blocked_reason': blockedReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? title,
      Value<String>? description,
      Value<String>? lot,
      Value<String>? zone,
      Value<String?>? assigneeId,
      Value<String>? priority,
      Value<String?>? dueDate,
      Value<String>? status,
      Value<int>? progress,
      Value<String>? blockedReason,
      Value<int>? rowid}) {
    return TasksCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      description: description ?? this.description,
      lot: lot ?? this.lot,
      zone: zone ?? this.zone,
      assigneeId: assigneeId ?? this.assigneeId,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      blockedReason: blockedReason ?? this.blockedReason,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (lot.present) {
      map['lot'] = Variable<String>(lot.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (blockedReason.present) {
      map['blocked_reason'] = Variable<String>(blockedReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('lot: $lot, ')
          ..write('zone: $zone, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('blockedReason: $blockedReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterventionsTable extends Interventions
    with TableInfo<$InterventionsTable, InterventionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterventionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lotMeta = const VerificationMeta('lot');
  @override
  late final GeneratedColumn<String> lot = GeneratedColumn<String>(
      'lot', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
      'zone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _assigneeIdMeta =
      const VerificationMeta('assigneeId');
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
      'assignee_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        title,
        lot,
        zone,
        assigneeId,
        startDate,
        endDate,
        note,
        status
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interventions';
  @override
  VerificationContext validateIntegrity(Insertable<InterventionRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('lot')) {
      context.handle(
          _lotMeta, lot.isAcceptableOrUnknown(data['lot']!, _lotMeta));
    }
    if (data.containsKey('zone')) {
      context.handle(
          _zoneMeta, zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta));
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
          _assigneeIdMeta,
          assigneeId.isAcceptableOrUnknown(
              data['assignee_id']!, _assigneeIdMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterventionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterventionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      lot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lot'])!,
      zone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}zone'])!,
      assigneeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assignee_id']),
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $InterventionsTable createAlias(String alias) {
    return $InterventionsTable(attachedDatabase, alias);
  }
}

class InterventionRow extends DataClass implements Insertable<InterventionRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String title;
  final String lot;
  final String zone;
  final String? assigneeId;
  final String startDate;
  final String endDate;
  final String note;
  final String status;
  const InterventionRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.title,
      required this.lot,
      required this.zone,
      this.assigneeId,
      required this.startDate,
      required this.endDate,
      required this.note,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['title'] = Variable<String>(title);
    map['lot'] = Variable<String>(lot);
    map['zone'] = Variable<String>(zone);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['note'] = Variable<String>(note);
    map['status'] = Variable<String>(status);
    return map;
  }

  InterventionsCompanion toCompanion(bool nullToAbsent) {
    return InterventionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      title: Value(title),
      lot: Value(lot),
      zone: Value(zone),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      startDate: Value(startDate),
      endDate: Value(endDate),
      note: Value(note),
      status: Value(status),
    );
  }

  factory InterventionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterventionRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      title: serializer.fromJson<String>(json['title']),
      lot: serializer.fromJson<String>(json['lot']),
      zone: serializer.fromJson<String>(json['zone']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      note: serializer.fromJson<String>(json['note']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'title': serializer.toJson<String>(title),
      'lot': serializer.toJson<String>(lot),
      'zone': serializer.toJson<String>(zone),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'note': serializer.toJson<String>(note),
      'status': serializer.toJson<String>(status),
    };
  }

  InterventionRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? title,
          String? lot,
          String? zone,
          Value<String?> assigneeId = const Value.absent(),
          String? startDate,
          String? endDate,
          String? note,
          String? status}) =>
      InterventionRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        title: title ?? this.title,
        lot: lot ?? this.lot,
        zone: zone ?? this.zone,
        assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        note: note ?? this.note,
        status: status ?? this.status,
      );
  InterventionRow copyWithCompanion(InterventionsCompanion data) {
    return InterventionRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      title: data.title.present ? data.title.value : this.title,
      lot: data.lot.present ? data.lot.value : this.lot,
      zone: data.zone.present ? data.zone.value : this.zone,
      assigneeId:
          data.assigneeId.present ? data.assigneeId.value : this.assigneeId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterventionRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('lot: $lot, ')
          ..write('zone: $zone, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('note: $note, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      title,
      lot,
      zone,
      assigneeId,
      startDate,
      endDate,
      note,
      status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterventionRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.title == this.title &&
          other.lot == this.lot &&
          other.zone == this.zone &&
          other.assigneeId == this.assigneeId &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.note == this.note &&
          other.status == this.status);
}

class InterventionsCompanion extends UpdateCompanion<InterventionRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> title;
  final Value<String> lot;
  final Value<String> zone;
  final Value<String?> assigneeId;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<String> note;
  final Value<String> status;
  final Value<int> rowid;
  const InterventionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.lot = const Value.absent(),
    this.zone = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterventionsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String title,
    this.lot = const Value.absent(),
    this.zone = const Value.absent(),
    this.assigneeId = const Value.absent(),
    required String startDate,
    required String endDate,
    this.note = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        title = Value(title),
        startDate = Value(startDate),
        endDate = Value(endDate),
        status = Value(status);
  static Insertable<InterventionRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? title,
    Expression<String>? lot,
    Expression<String>? zone,
    Expression<String>? assigneeId,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? note,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (lot != null) 'lot': lot,
      if (zone != null) 'zone': zone,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterventionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? title,
      Value<String>? lot,
      Value<String>? zone,
      Value<String?>? assigneeId,
      Value<String>? startDate,
      Value<String>? endDate,
      Value<String>? note,
      Value<String>? status,
      Value<int>? rowid}) {
    return InterventionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      lot: lot ?? this.lot,
      zone: zone ?? this.zone,
      assigneeId: assigneeId ?? this.assigneeId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      note: note ?? this.note,
      status: status ?? this.status,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (lot.present) {
      map['lot'] = Variable<String>(lot.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterventionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('lot: $lot, ')
          ..write('zone: $zone, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredFilesTable extends StoredFiles
    with TableInfo<$StoredFilesTable, FileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredFilesTable(this.attachedDatabase, [this._alias]);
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
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _uploadedByMeta =
      const VerificationMeta('uploadedBy');
  @override
  late final GeneratedColumn<String> uploadedBy = GeneratedColumn<String>(
      'uploaded_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
      'mime', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
      'size', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
      'sha256', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, projectId, uploadedBy, name, mime, size, sha256, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'files';
  @override
  VerificationContext validateIntegrity(Insertable<FileRow> instance,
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
    if (data.containsKey('uploaded_by')) {
      context.handle(
          _uploadedByMeta,
          uploadedBy.isAcceptableOrUnknown(
              data['uploaded_by']!, _uploadedByMeta));
    } else if (isInserting) {
      context.missing(_uploadedByMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
          _mimeMeta, mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta));
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
          _sizeMeta, size.isAcceptableOrUnknown(data['size']!, _sizeMeta));
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta,
          sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      uploadedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}uploaded_by'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      mime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mime'])!,
      size: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}size'])!,
      sha256: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sha256'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $StoredFilesTable createAlias(String alias) {
    return $StoredFilesTable(attachedDatabase, alias);
  }
}

class FileRow extends DataClass implements Insertable<FileRow> {
  final String id;
  final String projectId;
  final String uploadedBy;
  final String name;
  final String mime;
  final int size;
  final String sha256;
  final String createdAt;
  const FileRow(
      {required this.id,
      required this.projectId,
      required this.uploadedBy,
      required this.name,
      required this.mime,
      required this.size,
      required this.sha256,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['uploaded_by'] = Variable<String>(uploadedBy);
    map['name'] = Variable<String>(name);
    map['mime'] = Variable<String>(mime);
    map['size'] = Variable<int>(size);
    map['sha256'] = Variable<String>(sha256);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  StoredFilesCompanion toCompanion(bool nullToAbsent) {
    return StoredFilesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      uploadedBy: Value(uploadedBy),
      name: Value(name),
      mime: Value(mime),
      size: Value(size),
      sha256: Value(sha256),
      createdAt: Value(createdAt),
    );
  }

  factory FileRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      uploadedBy: serializer.fromJson<String>(json['uploadedBy']),
      name: serializer.fromJson<String>(json['name']),
      mime: serializer.fromJson<String>(json['mime']),
      size: serializer.fromJson<int>(json['size']),
      sha256: serializer.fromJson<String>(json['sha256']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'uploadedBy': serializer.toJson<String>(uploadedBy),
      'name': serializer.toJson<String>(name),
      'mime': serializer.toJson<String>(mime),
      'size': serializer.toJson<int>(size),
      'sha256': serializer.toJson<String>(sha256),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  FileRow copyWith(
          {String? id,
          String? projectId,
          String? uploadedBy,
          String? name,
          String? mime,
          int? size,
          String? sha256,
          String? createdAt}) =>
      FileRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        uploadedBy: uploadedBy ?? this.uploadedBy,
        name: name ?? this.name,
        mime: mime ?? this.mime,
        size: size ?? this.size,
        sha256: sha256 ?? this.sha256,
        createdAt: createdAt ?? this.createdAt,
      );
  FileRow copyWithCompanion(StoredFilesCompanion data) {
    return FileRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      uploadedBy:
          data.uploadedBy.present ? data.uploadedBy.value : this.uploadedBy,
      name: data.name.present ? data.name.value : this.name,
      mime: data.mime.present ? data.mime.value : this.mime,
      size: data.size.present ? data.size.value : this.size,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('name: $name, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('sha256: $sha256, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, projectId, uploadedBy, name, mime, size, sha256, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.uploadedBy == this.uploadedBy &&
          other.name == this.name &&
          other.mime == this.mime &&
          other.size == this.size &&
          other.sha256 == this.sha256 &&
          other.createdAt == this.createdAt);
}

class StoredFilesCompanion extends UpdateCompanion<FileRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> uploadedBy;
  final Value<String> name;
  final Value<String> mime;
  final Value<int> size;
  final Value<String> sha256;
  final Value<String> createdAt;
  final Value<int> rowid;
  const StoredFilesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.uploadedBy = const Value.absent(),
    this.name = const Value.absent(),
    this.mime = const Value.absent(),
    this.size = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredFilesCompanion.insert({
    required String id,
    required String projectId,
    required String uploadedBy,
    required String name,
    required String mime,
    required int size,
    required String sha256,
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        uploadedBy = Value(uploadedBy),
        name = Value(name),
        mime = Value(mime),
        size = Value(size),
        sha256 = Value(sha256),
        createdAt = Value(createdAt);
  static Insertable<FileRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? uploadedBy,
    Expression<String>? name,
    Expression<String>? mime,
    Expression<int>? size,
    Expression<String>? sha256,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (uploadedBy != null) 'uploaded_by': uploadedBy,
      if (name != null) 'name': name,
      if (mime != null) 'mime': mime,
      if (size != null) 'size': size,
      if (sha256 != null) 'sha256': sha256,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredFilesCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? uploadedBy,
      Value<String>? name,
      Value<String>? mime,
      Value<int>? size,
      Value<String>? sha256,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return StoredFilesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      name: name ?? this.name,
      mime: mime ?? this.mime,
      size: size ?? this.size,
      sha256: sha256 ?? this.sha256,
      createdAt: createdAt ?? this.createdAt,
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
    if (uploadedBy.present) {
      map['uploaded_by'] = Variable<String>(uploadedBy.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredFilesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('name: $name, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('sha256: $sha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, DocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lotMeta = const VerificationMeta('lot');
  @override
  late final GeneratedColumn<String> lot = GeneratedColumn<String>(
      'lot', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<String> fileId = GeneratedColumn<String>(
      'file_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES files (id)'));
  static const VerificationMeta _versionNumberMeta =
      const VerificationMeta('versionNumber');
  @override
  late final GeneratedColumn<int> versionNumber = GeneratedColumn<int>(
      'version_number', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        title,
        category,
        lot,
        description,
        fileId,
        versionNumber
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(Insertable<DocumentRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('lot')) {
      context.handle(
          _lotMeta, lot.isAcceptableOrUnknown(data['lot']!, _lotMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    } else if (isInserting) {
      context.missing(_fileIdMeta);
    }
    if (data.containsKey('version_number')) {
      context.handle(
          _versionNumberMeta,
          versionNumber.isAcceptableOrUnknown(
              data['version_number']!, _versionNumberMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      lot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lot'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_id'])!,
      versionNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version_number'])!,
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class DocumentRow extends DataClass implements Insertable<DocumentRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String title;
  final String category;
  final String lot;
  final String description;

  /// The file of the current version.
  final String fileId;
  final int versionNumber;
  const DocumentRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.title,
      required this.category,
      required this.lot,
      required this.description,
      required this.fileId,
      required this.versionNumber});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['lot'] = Variable<String>(lot);
    map['description'] = Variable<String>(description);
    map['file_id'] = Variable<String>(fileId);
    map['version_number'] = Variable<int>(versionNumber);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      title: Value(title),
      category: Value(category),
      lot: Value(lot),
      description: Value(description),
      fileId: Value(fileId),
      versionNumber: Value(versionNumber),
    );
  }

  factory DocumentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      lot: serializer.fromJson<String>(json['lot']),
      description: serializer.fromJson<String>(json['description']),
      fileId: serializer.fromJson<String>(json['fileId']),
      versionNumber: serializer.fromJson<int>(json['versionNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'lot': serializer.toJson<String>(lot),
      'description': serializer.toJson<String>(description),
      'fileId': serializer.toJson<String>(fileId),
      'versionNumber': serializer.toJson<int>(versionNumber),
    };
  }

  DocumentRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? title,
          String? category,
          String? lot,
          String? description,
          String? fileId,
          int? versionNumber}) =>
      DocumentRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        title: title ?? this.title,
        category: category ?? this.category,
        lot: lot ?? this.lot,
        description: description ?? this.description,
        fileId: fileId ?? this.fileId,
        versionNumber: versionNumber ?? this.versionNumber,
      );
  DocumentRow copyWithCompanion(DocumentsCompanion data) {
    return DocumentRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      lot: data.lot.present ? data.lot.value : this.lot,
      description:
          data.description.present ? data.description.value : this.description,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      versionNumber: data.versionNumber.present
          ? data.versionNumber.value
          : this.versionNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('lot: $lot, ')
          ..write('description: $description, ')
          ..write('fileId: $fileId, ')
          ..write('versionNumber: $versionNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      title,
      category,
      lot,
      description,
      fileId,
      versionNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.title == this.title &&
          other.category == this.category &&
          other.lot == this.lot &&
          other.description == this.description &&
          other.fileId == this.fileId &&
          other.versionNumber == this.versionNumber);
}

class DocumentsCompanion extends UpdateCompanion<DocumentRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> title;
  final Value<String> category;
  final Value<String> lot;
  final Value<String> description;
  final Value<String> fileId;
  final Value<int> versionNumber;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.lot = const Value.absent(),
    this.description = const Value.absent(),
    this.fileId = const Value.absent(),
    this.versionNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String title,
    required String category,
    this.lot = const Value.absent(),
    this.description = const Value.absent(),
    required String fileId,
    this.versionNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        title = Value(title),
        category = Value(category),
        fileId = Value(fileId);
  static Insertable<DocumentRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? lot,
    Expression<String>? description,
    Expression<String>? fileId,
    Expression<int>? versionNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (lot != null) 'lot': lot,
      if (description != null) 'description': description,
      if (fileId != null) 'file_id': fileId,
      if (versionNumber != null) 'version_number': versionNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? title,
      Value<String>? category,
      Value<String>? lot,
      Value<String>? description,
      Value<String>? fileId,
      Value<int>? versionNumber,
      Value<int>? rowid}) {
    return DocumentsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      category: category ?? this.category,
      lot: lot ?? this.lot,
      description: description ?? this.description,
      fileId: fileId ?? this.fileId,
      versionNumber: versionNumber ?? this.versionNumber,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (lot.present) {
      map['lot'] = Variable<String>(lot.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<String>(fileId.value);
    }
    if (versionNumber.present) {
      map['version_number'] = Variable<int>(versionNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('lot: $lot, ')
          ..write('description: $description, ')
          ..write('fileId: $fileId, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObservationsTable extends Observations
    with TableInfo<$ObservationsTable, ObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
      'zone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _severityMeta =
      const VerificationMeta('severity');
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
      'severity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assigneeIdMeta =
      const VerificationMeta('assigneeId');
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
      'assignee_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _documentIdMeta =
      const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
      'document_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES documents (id)'));
  static const VerificationMeta _pinXMeta = const VerificationMeta('pinX');
  @override
  late final GeneratedColumn<double> pinX = GeneratedColumn<double>(
      'pin_x', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _pinYMeta = const VerificationMeta('pinY');
  @override
  late final GeneratedColumn<double> pinY = GeneratedColumn<double>(
      'pin_y', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        title,
        description,
        zone,
        category,
        severity,
        status,
        assigneeId,
        dueDate,
        documentId,
        pinX,
        pinY
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observations';
  @override
  VerificationContext validateIntegrity(Insertable<ObservationRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('zone')) {
      context.handle(
          _zoneMeta, zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(_severityMeta,
          severity.isAcceptableOrUnknown(data['severity']!, _severityMeta));
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
          _assigneeIdMeta,
          assigneeId.isAcceptableOrUnknown(
              data['assignee_id']!, _assigneeIdMeta));
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
          _documentIdMeta,
          documentId.isAcceptableOrUnknown(
              data['document_id']!, _documentIdMeta));
    }
    if (data.containsKey('pin_x')) {
      context.handle(
          _pinXMeta, pinX.isAcceptableOrUnknown(data['pin_x']!, _pinXMeta));
    }
    if (data.containsKey('pin_y')) {
      context.handle(
          _pinYMeta, pinY.isAcceptableOrUnknown(data['pin_y']!, _pinYMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObservationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      zone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}zone'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      severity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}severity'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      assigneeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assignee_id']),
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      documentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}document_id']),
      pinX: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}pin_x']),
      pinY: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}pin_y']),
    );
  }

  @override
  $ObservationsTable createAlias(String alias) {
    return $ObservationsTable(attachedDatabase, alias);
  }
}

class ObservationRow extends DataClass implements Insertable<ObservationRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String title;
  final String description;
  final String zone;
  final String category;
  final String severity;
  final String status;
  final String? assigneeId;
  final String? dueDate;
  final String? documentId;
  final double? pinX;
  final double? pinY;
  const ObservationRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.title,
      required this.description,
      required this.zone,
      required this.category,
      required this.severity,
      required this.status,
      this.assigneeId,
      this.dueDate,
      this.documentId,
      this.pinX,
      this.pinY});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['zone'] = Variable<String>(zone);
    map['category'] = Variable<String>(category);
    map['severity'] = Variable<String>(severity);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<String>(documentId);
    }
    if (!nullToAbsent || pinX != null) {
      map['pin_x'] = Variable<double>(pinX);
    }
    if (!nullToAbsent || pinY != null) {
      map['pin_y'] = Variable<double>(pinY);
    }
    return map;
  }

  ObservationsCompanion toCompanion(bool nullToAbsent) {
    return ObservationsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      title: Value(title),
      description: Value(description),
      zone: Value(zone),
      category: Value(category),
      severity: Value(severity),
      status: Value(status),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      documentId: documentId == null && nullToAbsent
          ? const Value.absent()
          : Value(documentId),
      pinX: pinX == null && nullToAbsent ? const Value.absent() : Value(pinX),
      pinY: pinY == null && nullToAbsent ? const Value.absent() : Value(pinY),
    );
  }

  factory ObservationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObservationRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      zone: serializer.fromJson<String>(json['zone']),
      category: serializer.fromJson<String>(json['category']),
      severity: serializer.fromJson<String>(json['severity']),
      status: serializer.fromJson<String>(json['status']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      documentId: serializer.fromJson<String?>(json['documentId']),
      pinX: serializer.fromJson<double?>(json['pinX']),
      pinY: serializer.fromJson<double?>(json['pinY']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'zone': serializer.toJson<String>(zone),
      'category': serializer.toJson<String>(category),
      'severity': serializer.toJson<String>(severity),
      'status': serializer.toJson<String>(status),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'dueDate': serializer.toJson<String?>(dueDate),
      'documentId': serializer.toJson<String?>(documentId),
      'pinX': serializer.toJson<double?>(pinX),
      'pinY': serializer.toJson<double?>(pinY),
    };
  }

  ObservationRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? title,
          String? description,
          String? zone,
          String? category,
          String? severity,
          String? status,
          Value<String?> assigneeId = const Value.absent(),
          Value<String?> dueDate = const Value.absent(),
          Value<String?> documentId = const Value.absent(),
          Value<double?> pinX = const Value.absent(),
          Value<double?> pinY = const Value.absent()}) =>
      ObservationRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        title: title ?? this.title,
        description: description ?? this.description,
        zone: zone ?? this.zone,
        category: category ?? this.category,
        severity: severity ?? this.severity,
        status: status ?? this.status,
        assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        documentId: documentId.present ? documentId.value : this.documentId,
        pinX: pinX.present ? pinX.value : this.pinX,
        pinY: pinY.present ? pinY.value : this.pinY,
      );
  ObservationRow copyWithCompanion(ObservationsCompanion data) {
    return ObservationRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      zone: data.zone.present ? data.zone.value : this.zone,
      category: data.category.present ? data.category.value : this.category,
      severity: data.severity.present ? data.severity.value : this.severity,
      status: data.status.present ? data.status.value : this.status,
      assigneeId:
          data.assigneeId.present ? data.assigneeId.value : this.assigneeId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      documentId:
          data.documentId.present ? data.documentId.value : this.documentId,
      pinX: data.pinX.present ? data.pinX.value : this.pinX,
      pinY: data.pinY.present ? data.pinY.value : this.pinY,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('zone: $zone, ')
          ..write('category: $category, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('dueDate: $dueDate, ')
          ..write('documentId: $documentId, ')
          ..write('pinX: $pinX, ')
          ..write('pinY: $pinY')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      title,
      description,
      zone,
      category,
      severity,
      status,
      assigneeId,
      dueDate,
      documentId,
      pinX,
      pinY);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObservationRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.title == this.title &&
          other.description == this.description &&
          other.zone == this.zone &&
          other.category == this.category &&
          other.severity == this.severity &&
          other.status == this.status &&
          other.assigneeId == this.assigneeId &&
          other.dueDate == this.dueDate &&
          other.documentId == this.documentId &&
          other.pinX == this.pinX &&
          other.pinY == this.pinY);
}

class ObservationsCompanion extends UpdateCompanion<ObservationRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> title;
  final Value<String> description;
  final Value<String> zone;
  final Value<String> category;
  final Value<String> severity;
  final Value<String> status;
  final Value<String?> assigneeId;
  final Value<String?> dueDate;
  final Value<String?> documentId;
  final Value<double?> pinX;
  final Value<double?> pinY;
  final Value<int> rowid;
  const ObservationsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.zone = const Value.absent(),
    this.category = const Value.absent(),
    this.severity = const Value.absent(),
    this.status = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.documentId = const Value.absent(),
    this.pinX = const Value.absent(),
    this.pinY = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObservationsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.zone = const Value.absent(),
    required String category,
    required String severity,
    required String status,
    this.assigneeId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.documentId = const Value.absent(),
    this.pinX = const Value.absent(),
    this.pinY = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        title = Value(title),
        category = Value(category),
        severity = Value(severity),
        status = Value(status);
  static Insertable<ObservationRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? zone,
    Expression<String>? category,
    Expression<String>? severity,
    Expression<String>? status,
    Expression<String>? assigneeId,
    Expression<String>? dueDate,
    Expression<String>? documentId,
    Expression<double>? pinX,
    Expression<double>? pinY,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (zone != null) 'zone': zone,
      if (category != null) 'category': category,
      if (severity != null) 'severity': severity,
      if (status != null) 'status': status,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (dueDate != null) 'due_date': dueDate,
      if (documentId != null) 'document_id': documentId,
      if (pinX != null) 'pin_x': pinX,
      if (pinY != null) 'pin_y': pinY,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObservationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? title,
      Value<String>? description,
      Value<String>? zone,
      Value<String>? category,
      Value<String>? severity,
      Value<String>? status,
      Value<String?>? assigneeId,
      Value<String?>? dueDate,
      Value<String?>? documentId,
      Value<double?>? pinX,
      Value<double?>? pinY,
      Value<int>? rowid}) {
    return ObservationsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      description: description ?? this.description,
      zone: zone ?? this.zone,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      assigneeId: assigneeId ?? this.assigneeId,
      dueDate: dueDate ?? this.dueDate,
      documentId: documentId ?? this.documentId,
      pinX: pinX ?? this.pinX,
      pinY: pinY ?? this.pinY,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (pinX.present) {
      map['pin_x'] = Variable<double>(pinX.value);
    }
    if (pinY.present) {
      map['pin_y'] = Variable<double>(pinY.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObservationsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('zone: $zone, ')
          ..write('category: $category, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('dueDate: $dueDate, ')
          ..write('documentId: $documentId, ')
          ..write('pinX: $pinX, ')
          ..write('pinY: $pinY, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, NotificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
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
  static const VerificationMeta _dedupeKeyMeta =
      const VerificationMeta('dedupeKey');
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
      'dedupe_key', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        projectId,
        entityType,
        entityId,
        title,
        body,
        createdAt,
        readAt,
        dedupeKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(Insertable<NotificationRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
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
    if (data.containsKey('dedupe_key')) {
      context.handle(_dedupeKeyMeta,
          dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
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
      dedupeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dedupe_key']),
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class NotificationRow extends DataClass implements Insertable<NotificationRow> {
  final String id;
  final String userId;
  final String projectId;
  final String entityType;
  final String entityId;
  final String title;
  final String body;
  final String createdAt;
  final String? readAt;

  /// Keeps a reminder from being sent twice.
  final String? dedupeKey;
  const NotificationRow(
      {required this.id,
      required this.userId,
      required this.projectId,
      required this.entityType,
      required this.entityId,
      required this.title,
      required this.body,
      required this.createdAt,
      this.readAt,
      this.dedupeKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['project_id'] = Variable<String>(projectId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<String>(readAt);
    }
    if (!nullToAbsent || dedupeKey != null) {
      map['dedupe_key'] = Variable<String>(dedupeKey);
    }
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      userId: Value(userId),
      projectId: Value(projectId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      title: Value(title),
      body: Value(body),
      createdAt: Value(createdAt),
      readAt:
          readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
      dedupeKey: dedupeKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupeKey),
    );
  }

  factory NotificationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      readAt: serializer.fromJson<String?>(json['readAt']),
      dedupeKey: serializer.fromJson<String?>(json['dedupeKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'projectId': serializer.toJson<String>(projectId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<String>(createdAt),
      'readAt': serializer.toJson<String?>(readAt),
      'dedupeKey': serializer.toJson<String?>(dedupeKey),
    };
  }

  NotificationRow copyWith(
          {String? id,
          String? userId,
          String? projectId,
          String? entityType,
          String? entityId,
          String? title,
          String? body,
          String? createdAt,
          Value<String?> readAt = const Value.absent(),
          Value<String?> dedupeKey = const Value.absent()}) =>
      NotificationRow(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        projectId: projectId ?? this.projectId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        title: title ?? this.title,
        body: body ?? this.body,
        createdAt: createdAt ?? this.createdAt,
        readAt: readAt.present ? readAt.value : this.readAt,
        dedupeKey: dedupeKey.present ? dedupeKey.value : this.dedupeKey,
      );
  NotificationRow copyWithCompanion(NotificationsCompanion data) {
    return NotificationRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt, ')
          ..write('dedupeKey: $dedupeKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, projectId, entityType, entityId,
      title, body, createdAt, readAt, dedupeKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.projectId == this.projectId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.title == this.title &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.readAt == this.readAt &&
          other.dedupeKey == this.dedupeKey);
}

class NotificationsCompanion extends UpdateCompanion<NotificationRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> projectId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> createdAt;
  final Value<String?> readAt;
  final Value<String?> dedupeKey;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    required String userId,
    required String projectId,
    required String entityType,
    required String entityId,
    required String title,
    required String body,
    required String createdAt,
    this.readAt = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        projectId = Value(projectId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        title = Value(title),
        body = Value(body),
        createdAt = Value(createdAt);
  static Insertable<NotificationRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? projectId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? createdAt,
    Expression<String>? readAt,
    Expression<String>? dedupeKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (projectId != null) 'project_id': projectId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (readAt != null) 'read_at': readAt,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? projectId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? title,
      Value<String>? body,
      Value<String>? createdAt,
      Value<String?>? readAt,
      Value<String?>? dedupeKey,
      Value<int>? rowid}) {
    return NotificationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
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
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangesTable extends Changes with TableInfo<$ChangesTable, ChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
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
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actorIdMeta =
      const VerificationMeta('actorId');
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
      'actor_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
      'fields', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
      'at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        entityType,
        entityId,
        rev,
        kind,
        label,
        actorId,
        deviceId,
        fields,
        at
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'changes';
  @override
  VerificationContext validateIntegrity(Insertable<ChangeRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(_actorIdMeta,
          actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta));
    } else if (isInserting) {
      context.missing(_actorIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(_fieldsMeta,
          fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta));
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      actorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actor_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      fields: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fields'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $ChangesTable createAlias(String alias) {
    return $ChangesTable(attachedDatabase, alias);
  }
}

class ChangeRow extends DataClass implements Insertable<ChangeRow> {
  final int id;
  final String projectId;
  final String entityType;
  final String entityId;
  final int rev;
  final String kind;
  final String label;
  final String actorId;
  final String deviceId;

  /// `{"field": [before, after]}`.
  final String fields;
  final String at;
  const ChangeRow(
      {required this.id,
      required this.projectId,
      required this.entityType,
      required this.entityId,
      required this.rev,
      required this.kind,
      required this.label,
      required this.actorId,
      required this.deviceId,
      required this.fields,
      required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<String>(projectId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['rev'] = Variable<int>(rev);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['actor_id'] = Variable<String>(actorId);
    map['device_id'] = Variable<String>(deviceId);
    map['fields'] = Variable<String>(fields);
    map['at'] = Variable<String>(at);
    return map;
  }

  ChangesCompanion toCompanion(bool nullToAbsent) {
    return ChangesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      rev: Value(rev),
      kind: Value(kind),
      label: Value(label),
      actorId: Value(actorId),
      deviceId: Value(deviceId),
      fields: Value(fields),
      at: Value(at),
    );
  }

  factory ChangeRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeRow(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      rev: serializer.fromJson<int>(json['rev']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      actorId: serializer.fromJson<String>(json['actorId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      fields: serializer.fromJson<String>(json['fields']),
      at: serializer.fromJson<String>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<String>(projectId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'rev': serializer.toJson<int>(rev),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'actorId': serializer.toJson<String>(actorId),
      'deviceId': serializer.toJson<String>(deviceId),
      'fields': serializer.toJson<String>(fields),
      'at': serializer.toJson<String>(at),
    };
  }

  ChangeRow copyWith(
          {int? id,
          String? projectId,
          String? entityType,
          String? entityId,
          int? rev,
          String? kind,
          String? label,
          String? actorId,
          String? deviceId,
          String? fields,
          String? at}) =>
      ChangeRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        rev: rev ?? this.rev,
        kind: kind ?? this.kind,
        label: label ?? this.label,
        actorId: actorId ?? this.actorId,
        deviceId: deviceId ?? this.deviceId,
        fields: fields ?? this.fields,
        at: at ?? this.at,
      );
  ChangeRow copyWithCompanion(ChangesCompanion data) {
    return ChangeRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      rev: data.rev.present ? data.rev.value : this.rev,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      fields: data.fields.present ? data.fields.value : this.fields,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('actorId: $actorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('fields: $fields, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, entityType, entityId, rev,
      kind, label, actorId, deviceId, fields, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.rev == this.rev &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.actorId == this.actorId &&
          other.deviceId == this.deviceId &&
          other.fields == this.fields &&
          other.at == this.at);
}

class ChangesCompanion extends UpdateCompanion<ChangeRow> {
  final Value<int> id;
  final Value<String> projectId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<int> rev;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> actorId;
  final Value<String> deviceId;
  final Value<String> fields;
  final Value<String> at;
  const ChangesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.rev = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.actorId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.fields = const Value.absent(),
    this.at = const Value.absent(),
  });
  ChangesCompanion.insert({
    this.id = const Value.absent(),
    required String projectId,
    required String entityType,
    required String entityId,
    required int rev,
    required String kind,
    required String label,
    required String actorId,
    required String deviceId,
    required String fields,
    required String at,
  })  : projectId = Value(projectId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        rev = Value(rev),
        kind = Value(kind),
        label = Value(label),
        actorId = Value(actorId),
        deviceId = Value(deviceId),
        fields = Value(fields),
        at = Value(at);
  static Insertable<ChangeRow> custom({
    Expression<int>? id,
    Expression<String>? projectId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<int>? rev,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? actorId,
    Expression<String>? deviceId,
    Expression<String>? fields,
    Expression<String>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (rev != null) 'rev': rev,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (actorId != null) 'actor_id': actorId,
      if (deviceId != null) 'device_id': deviceId,
      if (fields != null) 'fields': fields,
      if (at != null) 'at': at,
    });
  }

  ChangesCompanion copyWith(
      {Value<int>? id,
      Value<String>? projectId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<int>? rev,
      Value<String>? kind,
      Value<String>? label,
      Value<String>? actorId,
      Value<String>? deviceId,
      Value<String>? fields,
      Value<String>? at}) {
    return ChangesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      rev: rev ?? this.rev,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      actorId: actorId ?? this.actorId,
      deviceId: deviceId ?? this.deviceId,
      fields: fields ?? this.fields,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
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
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('actorId: $actorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('fields: $fields, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $AppliedOperationsTable extends AppliedOperations
    with TableInfo<$AppliedOperationsTable, AppliedOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppliedOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _outcomeMeta =
      const VerificationMeta('outcome');
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
      'outcome', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
      'at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, userId, outcome, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applied_operations';
  @override
  VerificationContext validateIntegrity(
      Insertable<AppliedOperationRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(_outcomeMeta,
          outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta));
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppliedOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppliedOperationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      outcome: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}outcome'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $AppliedOperationsTable createAlias(String alias) {
    return $AppliedOperationsTable(attachedDatabase, alias);
  }
}

class AppliedOperationRow extends DataClass
    implements Insertable<AppliedOperationRow> {
  final String id;
  final String userId;
  final String outcome;
  final String at;
  const AppliedOperationRow(
      {required this.id,
      required this.userId,
      required this.outcome,
      required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['outcome'] = Variable<String>(outcome);
    map['at'] = Variable<String>(at);
    return map;
  }

  AppliedOperationsCompanion toCompanion(bool nullToAbsent) {
    return AppliedOperationsCompanion(
      id: Value(id),
      userId: Value(userId),
      outcome: Value(outcome),
      at: Value(at),
    );
  }

  factory AppliedOperationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppliedOperationRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      outcome: serializer.fromJson<String>(json['outcome']),
      at: serializer.fromJson<String>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'outcome': serializer.toJson<String>(outcome),
      'at': serializer.toJson<String>(at),
    };
  }

  AppliedOperationRow copyWith(
          {String? id, String? userId, String? outcome, String? at}) =>
      AppliedOperationRow(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        outcome: outcome ?? this.outcome,
        at: at ?? this.at,
      );
  AppliedOperationRow copyWithCompanion(AppliedOperationsCompanion data) {
    return AppliedOperationRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppliedOperationRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('outcome: $outcome, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, outcome, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppliedOperationRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.outcome == this.outcome &&
          other.at == this.at);
}

class AppliedOperationsCompanion extends UpdateCompanion<AppliedOperationRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> outcome;
  final Value<String> at;
  final Value<int> rowid;
  const AppliedOperationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppliedOperationsCompanion.insert({
    required String id,
    required String userId,
    required String outcome,
    required String at,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        outcome = Value(outcome),
        at = Value(at);
  static Insertable<AppliedOperationRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? outcome,
    Expression<String>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (outcome != null) 'outcome': outcome,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppliedOperationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? outcome,
      Value<String>? at,
      Value<int>? rowid}) {
    return AppliedOperationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      outcome: outcome ?? this.outcome,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppliedOperationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('outcome: $outcome, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentVersionsTable extends DocumentVersions
    with TableInfo<$DocumentVersionsTable, DocumentVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _documentIdMeta =
      const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
      'document_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES documents (id) ON DELETE CASCADE'));
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
      'number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<String> fileId = GeneratedColumn<String>(
      'file_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES files (id)'));
  static const VerificationMeta _indiceMeta = const VerificationMeta('indice');
  @override
  late final GeneratedColumn<String> indice = GeneratedColumn<String>(
      'indice', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _visaMeta = const VerificationMeta('visa');
  @override
  late final GeneratedColumn<String> visa = GeneratedColumn<String>(
      'visa', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _visaNoteMeta =
      const VerificationMeta('visaNote');
  @override
  late final GeneratedColumn<String> visaNote = GeneratedColumn<String>(
      'visa_note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _visaByMeta = const VerificationMeta('visaBy');
  @override
  late final GeneratedColumn<String> visaBy = GeneratedColumn<String>(
      'visa_by', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        documentId,
        number,
        fileId,
        indice,
        note,
        visa,
        visaNote,
        visaBy
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_versions';
  @override
  VerificationContext validateIntegrity(Insertable<DocumentVersionRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
          _documentIdMeta,
          documentId.isAcceptableOrUnknown(
              data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(_numberMeta,
          number.isAcceptableOrUnknown(data['number']!, _numberMeta));
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    } else if (isInserting) {
      context.missing(_fileIdMeta);
    }
    if (data.containsKey('indice')) {
      context.handle(_indiceMeta,
          indice.isAcceptableOrUnknown(data['indice']!, _indiceMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('visa')) {
      context.handle(
          _visaMeta, visa.isAcceptableOrUnknown(data['visa']!, _visaMeta));
    } else if (isInserting) {
      context.missing(_visaMeta);
    }
    if (data.containsKey('visa_note')) {
      context.handle(_visaNoteMeta,
          visaNote.isAcceptableOrUnknown(data['visa_note']!, _visaNoteMeta));
    }
    if (data.containsKey('visa_by')) {
      context.handle(_visaByMeta,
          visaBy.isAcceptableOrUnknown(data['visa_by']!, _visaByMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {documentId, number},
      ];
  @override
  DocumentVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentVersionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      documentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}document_id'])!,
      number: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}number'])!,
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_id'])!,
      indice: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}indice'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      visa: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visa'])!,
      visaNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visa_note'])!,
      visaBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visa_by']),
    );
  }

  @override
  $DocumentVersionsTable createAlias(String alias) {
    return $DocumentVersionsTable(attachedDatabase, alias);
  }
}

class DocumentVersionRow extends DataClass
    implements Insertable<DocumentVersionRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String documentId;
  final int number;
  final String fileId;
  final String indice;
  final String note;
  final String visa;
  final String visaNote;
  final String? visaBy;
  const DocumentVersionRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.documentId,
      required this.number,
      required this.fileId,
      required this.indice,
      required this.note,
      required this.visa,
      required this.visaNote,
      this.visaBy});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['document_id'] = Variable<String>(documentId);
    map['number'] = Variable<int>(number);
    map['file_id'] = Variable<String>(fileId);
    map['indice'] = Variable<String>(indice);
    map['note'] = Variable<String>(note);
    map['visa'] = Variable<String>(visa);
    map['visa_note'] = Variable<String>(visaNote);
    if (!nullToAbsent || visaBy != null) {
      map['visa_by'] = Variable<String>(visaBy);
    }
    return map;
  }

  DocumentVersionsCompanion toCompanion(bool nullToAbsent) {
    return DocumentVersionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      documentId: Value(documentId),
      number: Value(number),
      fileId: Value(fileId),
      indice: Value(indice),
      note: Value(note),
      visa: Value(visa),
      visaNote: Value(visaNote),
      visaBy:
          visaBy == null && nullToAbsent ? const Value.absent() : Value(visaBy),
    );
  }

  factory DocumentVersionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentVersionRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      documentId: serializer.fromJson<String>(json['documentId']),
      number: serializer.fromJson<int>(json['number']),
      fileId: serializer.fromJson<String>(json['fileId']),
      indice: serializer.fromJson<String>(json['indice']),
      note: serializer.fromJson<String>(json['note']),
      visa: serializer.fromJson<String>(json['visa']),
      visaNote: serializer.fromJson<String>(json['visaNote']),
      visaBy: serializer.fromJson<String?>(json['visaBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'documentId': serializer.toJson<String>(documentId),
      'number': serializer.toJson<int>(number),
      'fileId': serializer.toJson<String>(fileId),
      'indice': serializer.toJson<String>(indice),
      'note': serializer.toJson<String>(note),
      'visa': serializer.toJson<String>(visa),
      'visaNote': serializer.toJson<String>(visaNote),
      'visaBy': serializer.toJson<String?>(visaBy),
    };
  }

  DocumentVersionRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? documentId,
          int? number,
          String? fileId,
          String? indice,
          String? note,
          String? visa,
          String? visaNote,
          Value<String?> visaBy = const Value.absent()}) =>
      DocumentVersionRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        documentId: documentId ?? this.documentId,
        number: number ?? this.number,
        fileId: fileId ?? this.fileId,
        indice: indice ?? this.indice,
        note: note ?? this.note,
        visa: visa ?? this.visa,
        visaNote: visaNote ?? this.visaNote,
        visaBy: visaBy.present ? visaBy.value : this.visaBy,
      );
  DocumentVersionRow copyWithCompanion(DocumentVersionsCompanion data) {
    return DocumentVersionRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      documentId:
          data.documentId.present ? data.documentId.value : this.documentId,
      number: data.number.present ? data.number.value : this.number,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      indice: data.indice.present ? data.indice.value : this.indice,
      note: data.note.present ? data.note.value : this.note,
      visa: data.visa.present ? data.visa.value : this.visa,
      visaNote: data.visaNote.present ? data.visaNote.value : this.visaNote,
      visaBy: data.visaBy.present ? data.visaBy.value : this.visaBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVersionRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('documentId: $documentId, ')
          ..write('number: $number, ')
          ..write('fileId: $fileId, ')
          ..write('indice: $indice, ')
          ..write('note: $note, ')
          ..write('visa: $visa, ')
          ..write('visaNote: $visaNote, ')
          ..write('visaBy: $visaBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      documentId,
      number,
      fileId,
      indice,
      note,
      visa,
      visaNote,
      visaBy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentVersionRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.documentId == this.documentId &&
          other.number == this.number &&
          other.fileId == this.fileId &&
          other.indice == this.indice &&
          other.note == this.note &&
          other.visa == this.visa &&
          other.visaNote == this.visaNote &&
          other.visaBy == this.visaBy);
}

class DocumentVersionsCompanion extends UpdateCompanion<DocumentVersionRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> documentId;
  final Value<int> number;
  final Value<String> fileId;
  final Value<String> indice;
  final Value<String> note;
  final Value<String> visa;
  final Value<String> visaNote;
  final Value<String?> visaBy;
  final Value<int> rowid;
  const DocumentVersionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.documentId = const Value.absent(),
    this.number = const Value.absent(),
    this.fileId = const Value.absent(),
    this.indice = const Value.absent(),
    this.note = const Value.absent(),
    this.visa = const Value.absent(),
    this.visaNote = const Value.absent(),
    this.visaBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentVersionsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String documentId,
    required int number,
    required String fileId,
    this.indice = const Value.absent(),
    this.note = const Value.absent(),
    required String visa,
    this.visaNote = const Value.absent(),
    this.visaBy = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        documentId = Value(documentId),
        number = Value(number),
        fileId = Value(fileId),
        visa = Value(visa);
  static Insertable<DocumentVersionRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? documentId,
    Expression<int>? number,
    Expression<String>? fileId,
    Expression<String>? indice,
    Expression<String>? note,
    Expression<String>? visa,
    Expression<String>? visaNote,
    Expression<String>? visaBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (documentId != null) 'document_id': documentId,
      if (number != null) 'number': number,
      if (fileId != null) 'file_id': fileId,
      if (indice != null) 'indice': indice,
      if (note != null) 'note': note,
      if (visa != null) 'visa': visa,
      if (visaNote != null) 'visa_note': visaNote,
      if (visaBy != null) 'visa_by': visaBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentVersionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? documentId,
      Value<int>? number,
      Value<String>? fileId,
      Value<String>? indice,
      Value<String>? note,
      Value<String>? visa,
      Value<String>? visaNote,
      Value<String?>? visaBy,
      Value<int>? rowid}) {
    return DocumentVersionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      documentId: documentId ?? this.documentId,
      number: number ?? this.number,
      fileId: fileId ?? this.fileId,
      indice: indice ?? this.indice,
      note: note ?? this.note,
      visa: visa ?? this.visa,
      visaNote: visaNote ?? this.visaNote,
      visaBy: visaBy ?? this.visaBy,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<String>(fileId.value);
    }
    if (indice.present) {
      map['indice'] = Variable<String>(indice.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (visa.present) {
      map['visa'] = Variable<String>(visa.value);
    }
    if (visaNote.present) {
      map['visa_note'] = Variable<String>(visaNote.value);
    }
    if (visaBy.present) {
      map['visa_by'] = Variable<String>(visaBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVersionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('documentId: $documentId, ')
          ..write('number: $number, ')
          ..write('fileId: $fileId, ')
          ..write('indice: $indice, ')
          ..write('note: $note, ')
          ..write('visa: $visa, ')
          ..write('visaNote: $visaNote, ')
          ..write('visaBy: $visaBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CorrectiveActionsTable extends CorrectiveActions
    with TableInfo<$CorrectiveActionsTable, CorrectiveActionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorrectiveActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _observationIdMeta =
      const VerificationMeta('observationId');
  @override
  late final GeneratedColumn<String> observationId = GeneratedColumn<String>(
      'observation_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES observations (id) ON DELETE CASCADE'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assigneeIdMeta =
      const VerificationMeta('assigneeId');
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
      'assignee_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _resultNoteMeta =
      const VerificationMeta('resultNote');
  @override
  late final GeneratedColumn<String> resultNote = GeneratedColumn<String>(
      'result_note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        observationId,
        description,
        assigneeId,
        dueDate,
        status,
        resultNote
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrective_actions';
  @override
  VerificationContext validateIntegrity(
      Insertable<CorrectiveActionRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('observation_id')) {
      context.handle(
          _observationIdMeta,
          observationId.isAcceptableOrUnknown(
              data['observation_id']!, _observationIdMeta));
    } else if (isInserting) {
      context.missing(_observationIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
          _assigneeIdMeta,
          assigneeId.isAcceptableOrUnknown(
              data['assignee_id']!, _assigneeIdMeta));
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('result_note')) {
      context.handle(
          _resultNoteMeta,
          resultNote.isAcceptableOrUnknown(
              data['result_note']!, _resultNoteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CorrectiveActionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CorrectiveActionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      observationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observation_id'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      assigneeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assignee_id']),
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      resultNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result_note'])!,
    );
  }

  @override
  $CorrectiveActionsTable createAlias(String alias) {
    return $CorrectiveActionsTable(attachedDatabase, alias);
  }
}

class CorrectiveActionRow extends DataClass
    implements Insertable<CorrectiveActionRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String observationId;
  final String description;
  final String? assigneeId;
  final String? dueDate;
  final String status;
  final String resultNote;
  const CorrectiveActionRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.observationId,
      required this.description,
      this.assigneeId,
      this.dueDate,
      required this.status,
      required this.resultNote});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['observation_id'] = Variable<String>(observationId);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['status'] = Variable<String>(status);
    map['result_note'] = Variable<String>(resultNote);
    return map;
  }

  CorrectiveActionsCompanion toCompanion(bool nullToAbsent) {
    return CorrectiveActionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      observationId: Value(observationId),
      description: Value(description),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      status: Value(status),
      resultNote: Value(resultNote),
    );
  }

  factory CorrectiveActionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CorrectiveActionRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      observationId: serializer.fromJson<String>(json['observationId']),
      description: serializer.fromJson<String>(json['description']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      status: serializer.fromJson<String>(json['status']),
      resultNote: serializer.fromJson<String>(json['resultNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'observationId': serializer.toJson<String>(observationId),
      'description': serializer.toJson<String>(description),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'dueDate': serializer.toJson<String?>(dueDate),
      'status': serializer.toJson<String>(status),
      'resultNote': serializer.toJson<String>(resultNote),
    };
  }

  CorrectiveActionRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? observationId,
          String? description,
          Value<String?> assigneeId = const Value.absent(),
          Value<String?> dueDate = const Value.absent(),
          String? status,
          String? resultNote}) =>
      CorrectiveActionRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        observationId: observationId ?? this.observationId,
        description: description ?? this.description,
        assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        status: status ?? this.status,
        resultNote: resultNote ?? this.resultNote,
      );
  CorrectiveActionRow copyWithCompanion(CorrectiveActionsCompanion data) {
    return CorrectiveActionRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      observationId: data.observationId.present
          ? data.observationId.value
          : this.observationId,
      description:
          data.description.present ? data.description.value : this.description,
      assigneeId:
          data.assigneeId.present ? data.assigneeId.value : this.assigneeId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      status: data.status.present ? data.status.value : this.status,
      resultNote:
          data.resultNote.present ? data.resultNote.value : this.resultNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CorrectiveActionRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('observationId: $observationId, ')
          ..write('description: $description, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('resultNote: $resultNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      observationId,
      description,
      assigneeId,
      dueDate,
      status,
      resultNote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CorrectiveActionRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.observationId == this.observationId &&
          other.description == this.description &&
          other.assigneeId == this.assigneeId &&
          other.dueDate == this.dueDate &&
          other.status == this.status &&
          other.resultNote == this.resultNote);
}

class CorrectiveActionsCompanion extends UpdateCompanion<CorrectiveActionRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> observationId;
  final Value<String> description;
  final Value<String?> assigneeId;
  final Value<String?> dueDate;
  final Value<String> status;
  final Value<String> resultNote;
  final Value<int> rowid;
  const CorrectiveActionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.observationId = const Value.absent(),
    this.description = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.resultNote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorrectiveActionsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String observationId,
    required String description,
    this.assigneeId = const Value.absent(),
    this.dueDate = const Value.absent(),
    required String status,
    this.resultNote = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        observationId = Value(observationId),
        description = Value(description),
        status = Value(status);
  static Insertable<CorrectiveActionRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? observationId,
    Expression<String>? description,
    Expression<String>? assigneeId,
    Expression<String>? dueDate,
    Expression<String>? status,
    Expression<String>? resultNote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (observationId != null) 'observation_id': observationId,
      if (description != null) 'description': description,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (dueDate != null) 'due_date': dueDate,
      if (status != null) 'status': status,
      if (resultNote != null) 'result_note': resultNote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorrectiveActionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? observationId,
      Value<String>? description,
      Value<String?>? assigneeId,
      Value<String?>? dueDate,
      Value<String>? status,
      Value<String>? resultNote,
      Value<int>? rowid}) {
    return CorrectiveActionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      observationId: observationId ?? this.observationId,
      description: description ?? this.description,
      assigneeId: assigneeId ?? this.assigneeId,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      resultNote: resultNote ?? this.resultNote,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (observationId.present) {
      map['observation_id'] = Variable<String>(observationId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (resultNote.present) {
      map['result_note'] = Variable<String>(resultNote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorrectiveActionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('observationId: $observationId, ')
          ..write('description: $description, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('resultNote: $resultNote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, JournalEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weatherMeta =
      const VerificationMeta('weather');
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
      'weather', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _temperatureMeta =
      const VerificationMeta('temperature');
  @override
  late final GeneratedColumn<int> temperature = GeneratedColumn<int>(
      'temperature', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _workforceMeta =
      const VerificationMeta('workforce');
  @override
  late final GeneratedColumn<int> workforce = GeneratedColumn<int>(
      'workforce', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _workDoneMeta =
      const VerificationMeta('workDone');
  @override
  late final GeneratedColumn<String> workDone = GeneratedColumn<String>(
      'work_done', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deliveriesMeta =
      const VerificationMeta('deliveries');
  @override
  late final GeneratedColumn<String> deliveries = GeneratedColumn<String>(
      'deliveries', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _incidentsMeta =
      const VerificationMeta('incidents');
  @override
  late final GeneratedColumn<String> incidents = GeneratedColumn<String>(
      'incidents', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        date,
        weather,
        temperature,
        workforce,
        workDone,
        deliveries,
        incidents
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(Insertable<JournalEntryRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weather')) {
      context.handle(_weatherMeta,
          weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta));
    } else if (isInserting) {
      context.missing(_weatherMeta);
    }
    if (data.containsKey('temperature')) {
      context.handle(
          _temperatureMeta,
          temperature.isAcceptableOrUnknown(
              data['temperature']!, _temperatureMeta));
    }
    if (data.containsKey('workforce')) {
      context.handle(_workforceMeta,
          workforce.isAcceptableOrUnknown(data['workforce']!, _workforceMeta));
    }
    if (data.containsKey('work_done')) {
      context.handle(_workDoneMeta,
          workDone.isAcceptableOrUnknown(data['work_done']!, _workDoneMeta));
    } else if (isInserting) {
      context.missing(_workDoneMeta);
    }
    if (data.containsKey('deliveries')) {
      context.handle(
          _deliveriesMeta,
          deliveries.isAcceptableOrUnknown(
              data['deliveries']!, _deliveriesMeta));
    }
    if (data.containsKey('incidents')) {
      context.handle(_incidentsMeta,
          incidents.isAcceptableOrUnknown(data['incidents']!, _incidentsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      weather: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}weather'])!,
      temperature: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}temperature']),
      workforce: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}workforce'])!,
      workDone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}work_done'])!,
      deliveries: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deliveries'])!,
      incidents: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}incidents'])!,
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class JournalEntryRow extends DataClass implements Insertable<JournalEntryRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String date;
  final String weather;
  final int? temperature;
  final int workforce;
  final String workDone;
  final String deliveries;
  final String incidents;
  const JournalEntryRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.date,
      required this.weather,
      this.temperature,
      required this.workforce,
      required this.workDone,
      required this.deliveries,
      required this.incidents});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['date'] = Variable<String>(date);
    map['weather'] = Variable<String>(weather);
    if (!nullToAbsent || temperature != null) {
      map['temperature'] = Variable<int>(temperature);
    }
    map['workforce'] = Variable<int>(workforce);
    map['work_done'] = Variable<String>(workDone);
    map['deliveries'] = Variable<String>(deliveries);
    map['incidents'] = Variable<String>(incidents);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      date: Value(date),
      weather: Value(weather),
      temperature: temperature == null && nullToAbsent
          ? const Value.absent()
          : Value(temperature),
      workforce: Value(workforce),
      workDone: Value(workDone),
      deliveries: Value(deliveries),
      incidents: Value(incidents),
    );
  }

  factory JournalEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntryRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      date: serializer.fromJson<String>(json['date']),
      weather: serializer.fromJson<String>(json['weather']),
      temperature: serializer.fromJson<int?>(json['temperature']),
      workforce: serializer.fromJson<int>(json['workforce']),
      workDone: serializer.fromJson<String>(json['workDone']),
      deliveries: serializer.fromJson<String>(json['deliveries']),
      incidents: serializer.fromJson<String>(json['incidents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'date': serializer.toJson<String>(date),
      'weather': serializer.toJson<String>(weather),
      'temperature': serializer.toJson<int?>(temperature),
      'workforce': serializer.toJson<int>(workforce),
      'workDone': serializer.toJson<String>(workDone),
      'deliveries': serializer.toJson<String>(deliveries),
      'incidents': serializer.toJson<String>(incidents),
    };
  }

  JournalEntryRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? date,
          String? weather,
          Value<int?> temperature = const Value.absent(),
          int? workforce,
          String? workDone,
          String? deliveries,
          String? incidents}) =>
      JournalEntryRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        date: date ?? this.date,
        weather: weather ?? this.weather,
        temperature: temperature.present ? temperature.value : this.temperature,
        workforce: workforce ?? this.workforce,
        workDone: workDone ?? this.workDone,
        deliveries: deliveries ?? this.deliveries,
        incidents: incidents ?? this.incidents,
      );
  JournalEntryRow copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntryRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      date: data.date.present ? data.date.value : this.date,
      weather: data.weather.present ? data.weather.value : this.weather,
      temperature:
          data.temperature.present ? data.temperature.value : this.temperature,
      workforce: data.workforce.present ? data.workforce.value : this.workforce,
      workDone: data.workDone.present ? data.workDone.value : this.workDone,
      deliveries:
          data.deliveries.present ? data.deliveries.value : this.deliveries,
      incidents: data.incidents.present ? data.incidents.value : this.incidents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntryRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('weather: $weather, ')
          ..write('temperature: $temperature, ')
          ..write('workforce: $workforce, ')
          ..write('workDone: $workDone, ')
          ..write('deliveries: $deliveries, ')
          ..write('incidents: $incidents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      date,
      weather,
      temperature,
      workforce,
      workDone,
      deliveries,
      incidents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntryRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.date == this.date &&
          other.weather == this.weather &&
          other.temperature == this.temperature &&
          other.workforce == this.workforce &&
          other.workDone == this.workDone &&
          other.deliveries == this.deliveries &&
          other.incidents == this.incidents);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntryRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> date;
  final Value<String> weather;
  final Value<int?> temperature;
  final Value<int> workforce;
  final Value<String> workDone;
  final Value<String> deliveries;
  final Value<String> incidents;
  final Value<int> rowid;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.date = const Value.absent(),
    this.weather = const Value.absent(),
    this.temperature = const Value.absent(),
    this.workforce = const Value.absent(),
    this.workDone = const Value.absent(),
    this.deliveries = const Value.absent(),
    this.incidents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String date,
    required String weather,
    this.temperature = const Value.absent(),
    this.workforce = const Value.absent(),
    required String workDone,
    this.deliveries = const Value.absent(),
    this.incidents = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        date = Value(date),
        weather = Value(weather),
        workDone = Value(workDone);
  static Insertable<JournalEntryRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? date,
    Expression<String>? weather,
    Expression<int>? temperature,
    Expression<int>? workforce,
    Expression<String>? workDone,
    Expression<String>? deliveries,
    Expression<String>? incidents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (date != null) 'date': date,
      if (weather != null) 'weather': weather,
      if (temperature != null) 'temperature': temperature,
      if (workforce != null) 'workforce': workforce,
      if (workDone != null) 'work_done': workDone,
      if (deliveries != null) 'deliveries': deliveries,
      if (incidents != null) 'incidents': incidents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? date,
      Value<String>? weather,
      Value<int?>? temperature,
      Value<int>? workforce,
      Value<String>? workDone,
      Value<String>? deliveries,
      Value<String>? incidents,
      Value<int>? rowid}) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      date: date ?? this.date,
      weather: weather ?? this.weather,
      temperature: temperature ?? this.temperature,
      workforce: workforce ?? this.workforce,
      workDone: workDone ?? this.workDone,
      deliveries: deliveries ?? this.deliveries,
      incidents: incidents ?? this.incidents,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<int>(temperature.value);
    }
    if (workforce.present) {
      map['workforce'] = Variable<int>(workforce.value);
    }
    if (workDone.present) {
      map['work_done'] = Variable<String>(workDone.value);
    }
    if (deliveries.present) {
      map['deliveries'] = Variable<String>(deliveries.value);
    }
    if (incidents.present) {
      map['incidents'] = Variable<String>(incidents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('weather: $weather, ')
          ..write('temperature: $temperature, ')
          ..write('workforce: $workforce, ')
          ..write('workDone: $workDone, ')
          ..write('deliveries: $deliveries, ')
          ..write('incidents: $incidents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<String> fileId = GeneratedColumn<String>(
      'file_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES files (id)'));
  static const VerificationMeta _captionMeta =
      const VerificationMeta('caption');
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
      'caption', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
      'zone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _takenAtMeta =
      const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<String> takenAt = GeneratedColumn<String>(
      'taken_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _parentTypeMeta =
      const VerificationMeta('parentType');
  @override
  late final GeneratedColumn<String> parentType = GeneratedColumn<String>(
      'parent_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        fileId,
        caption,
        zone,
        takenAt,
        parentType,
        parentId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photos';
  @override
  VerificationContext validateIntegrity(Insertable<PhotoRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    } else if (isInserting) {
      context.missing(_fileIdMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(_captionMeta,
          caption.isAcceptableOrUnknown(data['caption']!, _captionMeta));
    }
    if (data.containsKey('zone')) {
      context.handle(
          _zoneMeta, zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta));
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta,
          takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    }
    if (data.containsKey('parent_type')) {
      context.handle(
          _parentTypeMeta,
          parentType.isAcceptableOrUnknown(
              data['parent_type']!, _parentTypeMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_id'])!,
      caption: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}caption'])!,
      zone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}zone'])!,
      takenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taken_at']),
      parentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_type']),
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_id']),
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String fileId;
  final String caption;
  final String zone;
  final String? takenAt;
  final String? parentType;
  final String? parentId;
  const PhotoRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.fileId,
      required this.caption,
      required this.zone,
      this.takenAt,
      this.parentType,
      this.parentId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['file_id'] = Variable<String>(fileId);
    map['caption'] = Variable<String>(caption);
    map['zone'] = Variable<String>(zone);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<String>(takenAt);
    }
    if (!nullToAbsent || parentType != null) {
      map['parent_type'] = Variable<String>(parentType);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      fileId: Value(fileId),
      caption: Value(caption),
      zone: Value(zone),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      parentType: parentType == null && nullToAbsent
          ? const Value.absent()
          : Value(parentType),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
    );
  }

  factory PhotoRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      fileId: serializer.fromJson<String>(json['fileId']),
      caption: serializer.fromJson<String>(json['caption']),
      zone: serializer.fromJson<String>(json['zone']),
      takenAt: serializer.fromJson<String?>(json['takenAt']),
      parentType: serializer.fromJson<String?>(json['parentType']),
      parentId: serializer.fromJson<String?>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'fileId': serializer.toJson<String>(fileId),
      'caption': serializer.toJson<String>(caption),
      'zone': serializer.toJson<String>(zone),
      'takenAt': serializer.toJson<String?>(takenAt),
      'parentType': serializer.toJson<String?>(parentType),
      'parentId': serializer.toJson<String?>(parentId),
    };
  }

  PhotoRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? fileId,
          String? caption,
          String? zone,
          Value<String?> takenAt = const Value.absent(),
          Value<String?> parentType = const Value.absent(),
          Value<String?> parentId = const Value.absent()}) =>
      PhotoRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        fileId: fileId ?? this.fileId,
        caption: caption ?? this.caption,
        zone: zone ?? this.zone,
        takenAt: takenAt.present ? takenAt.value : this.takenAt,
        parentType: parentType.present ? parentType.value : this.parentType,
        parentId: parentId.present ? parentId.value : this.parentId,
      );
  PhotoRow copyWithCompanion(PhotosCompanion data) {
    return PhotoRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      caption: data.caption.present ? data.caption.value : this.caption,
      zone: data.zone.present ? data.zone.value : this.zone,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      parentType:
          data.parentType.present ? data.parentType.value : this.parentType,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fileId: $fileId, ')
          ..write('caption: $caption, ')
          ..write('zone: $zone, ')
          ..write('takenAt: $takenAt, ')
          ..write('parentType: $parentType, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      fileId,
      caption,
      zone,
      takenAt,
      parentType,
      parentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.fileId == this.fileId &&
          other.caption == this.caption &&
          other.zone == this.zone &&
          other.takenAt == this.takenAt &&
          other.parentType == this.parentType &&
          other.parentId == this.parentId);
}

class PhotosCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> fileId;
  final Value<String> caption;
  final Value<String> zone;
  final Value<String?> takenAt;
  final Value<String?> parentType;
  final Value<String?> parentId;
  final Value<int> rowid;
  const PhotosCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.fileId = const Value.absent(),
    this.caption = const Value.absent(),
    this.zone = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.parentType = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotosCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String fileId,
    this.caption = const Value.absent(),
    this.zone = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.parentType = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        fileId = Value(fileId);
  static Insertable<PhotoRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? fileId,
    Expression<String>? caption,
    Expression<String>? zone,
    Expression<String>? takenAt,
    Expression<String>? parentType,
    Expression<String>? parentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (fileId != null) 'file_id': fileId,
      if (caption != null) 'caption': caption,
      if (zone != null) 'zone': zone,
      if (takenAt != null) 'taken_at': takenAt,
      if (parentType != null) 'parent_type': parentType,
      if (parentId != null) 'parent_id': parentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotosCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? fileId,
      Value<String>? caption,
      Value<String>? zone,
      Value<String?>? takenAt,
      Value<String?>? parentType,
      Value<String?>? parentId,
      Value<int>? rowid}) {
    return PhotosCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      fileId: fileId ?? this.fileId,
      caption: caption ?? this.caption,
      zone: zone ?? this.zone,
      takenAt: takenAt ?? this.takenAt,
      parentType: parentType ?? this.parentType,
      parentId: parentId ?? this.parentId,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<String>(fileId.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<String>(takenAt.value);
    }
    if (parentType.present) {
      map['parent_type'] = Variable<String>(parentType.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotosCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fileId: $fileId, ')
          ..write('caption: $caption, ')
          ..write('zone: $zone, ')
          ..write('takenAt: $takenAt, ')
          ..write('parentType: $parentType, ')
          ..write('parentId: $parentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitsTable extends Visits with TableInfo<$VisitsTable, VisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _purposeMeta =
      const VerificationMeta('purpose');
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
      'purpose', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attendeesMeta =
      const VerificationMeta('attendees');
  @override
  late final GeneratedColumn<String> attendees = GeneratedColumn<String>(
      'attendees', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _findingsMeta =
      const VerificationMeta('findings');
  @override
  late final GeneratedColumn<String> findings = GeneratedColumn<String>(
      'findings', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        date,
        purpose,
        attendees,
        findings,
        status
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visits';
  @override
  VerificationContext validateIntegrity(Insertable<VisitRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(_purposeMeta,
          purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta));
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('attendees')) {
      context.handle(_attendeesMeta,
          attendees.isAcceptableOrUnknown(data['attendees']!, _attendeesMeta));
    }
    if (data.containsKey('findings')) {
      context.handle(_findingsMeta,
          findings.isAcceptableOrUnknown(data['findings']!, _findingsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      purpose: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purpose'])!,
      attendees: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}attendees'])!,
      findings: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}findings'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $VisitsTable createAlias(String alias) {
    return $VisitsTable(attachedDatabase, alias);
  }
}

class VisitRow extends DataClass implements Insertable<VisitRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String date;
  final String purpose;
  final String attendees;
  final String findings;
  final String status;
  const VisitRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.date,
      required this.purpose,
      required this.attendees,
      required this.findings,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['date'] = Variable<String>(date);
    map['purpose'] = Variable<String>(purpose);
    map['attendees'] = Variable<String>(attendees);
    map['findings'] = Variable<String>(findings);
    map['status'] = Variable<String>(status);
    return map;
  }

  VisitsCompanion toCompanion(bool nullToAbsent) {
    return VisitsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      date: Value(date),
      purpose: Value(purpose),
      attendees: Value(attendees),
      findings: Value(findings),
      status: Value(status),
    );
  }

  factory VisitRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      date: serializer.fromJson<String>(json['date']),
      purpose: serializer.fromJson<String>(json['purpose']),
      attendees: serializer.fromJson<String>(json['attendees']),
      findings: serializer.fromJson<String>(json['findings']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'date': serializer.toJson<String>(date),
      'purpose': serializer.toJson<String>(purpose),
      'attendees': serializer.toJson<String>(attendees),
      'findings': serializer.toJson<String>(findings),
      'status': serializer.toJson<String>(status),
    };
  }

  VisitRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? date,
          String? purpose,
          String? attendees,
          String? findings,
          String? status}) =>
      VisitRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        date: date ?? this.date,
        purpose: purpose ?? this.purpose,
        attendees: attendees ?? this.attendees,
        findings: findings ?? this.findings,
        status: status ?? this.status,
      );
  VisitRow copyWithCompanion(VisitsCompanion data) {
    return VisitRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      date: data.date.present ? data.date.value : this.date,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      attendees: data.attendees.present ? data.attendees.value : this.attendees,
      findings: data.findings.present ? data.findings.value : this.findings,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('purpose: $purpose, ')
          ..write('attendees: $attendees, ')
          ..write('findings: $findings, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      date,
      purpose,
      attendees,
      findings,
      status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.date == this.date &&
          other.purpose == this.purpose &&
          other.attendees == this.attendees &&
          other.findings == this.findings &&
          other.status == this.status);
}

class VisitsCompanion extends UpdateCompanion<VisitRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> date;
  final Value<String> purpose;
  final Value<String> attendees;
  final Value<String> findings;
  final Value<String> status;
  final Value<int> rowid;
  const VisitsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.date = const Value.absent(),
    this.purpose = const Value.absent(),
    this.attendees = const Value.absent(),
    this.findings = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String date,
    required String purpose,
    this.attendees = const Value.absent(),
    this.findings = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        date = Value(date),
        purpose = Value(purpose),
        status = Value(status);
  static Insertable<VisitRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? date,
    Expression<String>? purpose,
    Expression<String>? attendees,
    Expression<String>? findings,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (date != null) 'date': date,
      if (purpose != null) 'purpose': purpose,
      if (attendees != null) 'attendees': attendees,
      if (findings != null) 'findings': findings,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? date,
      Value<String>? purpose,
      Value<String>? attendees,
      Value<String>? findings,
      Value<String>? status,
      Value<int>? rowid}) {
    return VisitsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      date: date ?? this.date,
      purpose: purpose ?? this.purpose,
      attendees: attendees ?? this.attendees,
      findings: findings ?? this.findings,
      status: status ?? this.status,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (attendees.present) {
      map['attendees'] = Variable<String>(attendees.value);
    }
    if (findings.present) {
      map['findings'] = Variable<String>(findings.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('purpose: $purpose, ')
          ..write('attendees: $attendees, ')
          ..write('findings: $findings, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeetingsTable extends Meetings
    with TableInfo<$MeetingsTable, MeetingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectMeta =
      const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
      'subject', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attendeesMeta =
      const VerificationMeta('attendees');
  @override
  late final GeneratedColumn<String> attendees = GeneratedColumn<String>(
      'attendees', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _minutesMeta =
      const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<String> minutes = GeneratedColumn<String>(
      'minutes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _decisionsMeta =
      const VerificationMeta('decisions');
  @override
  late final GeneratedColumn<String> decisions = GeneratedColumn<String>(
      'decisions', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _nextDateMeta =
      const VerificationMeta('nextDate');
  @override
  late final GeneratedColumn<String> nextDate = GeneratedColumn<String>(
      'next_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        date,
        subject,
        attendees,
        minutes,
        decisions,
        nextDate,
        status
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meetings';
  @override
  VerificationContext validateIntegrity(Insertable<MeetingRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta,
          subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('attendees')) {
      context.handle(_attendeesMeta,
          attendees.isAcceptableOrUnknown(data['attendees']!, _attendeesMeta));
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta,
          minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    }
    if (data.containsKey('decisions')) {
      context.handle(_decisionsMeta,
          decisions.isAcceptableOrUnknown(data['decisions']!, _decisionsMeta));
    }
    if (data.containsKey('next_date')) {
      context.handle(_nextDateMeta,
          nextDate.isAcceptableOrUnknown(data['next_date']!, _nextDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeetingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeetingRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      subject: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      attendees: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}attendees'])!,
      minutes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}minutes'])!,
      decisions: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}decisions'])!,
      nextDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}next_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $MeetingsTable createAlias(String alias) {
    return $MeetingsTable(attachedDatabase, alias);
  }
}

class MeetingRow extends DataClass implements Insertable<MeetingRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String date;
  final String subject;
  final String attendees;
  final String minutes;
  final String decisions;
  final String? nextDate;
  final String status;
  const MeetingRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.date,
      required this.subject,
      required this.attendees,
      required this.minutes,
      required this.decisions,
      this.nextDate,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['date'] = Variable<String>(date);
    map['subject'] = Variable<String>(subject);
    map['attendees'] = Variable<String>(attendees);
    map['minutes'] = Variable<String>(minutes);
    map['decisions'] = Variable<String>(decisions);
    if (!nullToAbsent || nextDate != null) {
      map['next_date'] = Variable<String>(nextDate);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  MeetingsCompanion toCompanion(bool nullToAbsent) {
    return MeetingsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      date: Value(date),
      subject: Value(subject),
      attendees: Value(attendees),
      minutes: Value(minutes),
      decisions: Value(decisions),
      nextDate: nextDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDate),
      status: Value(status),
    );
  }

  factory MeetingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeetingRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      date: serializer.fromJson<String>(json['date']),
      subject: serializer.fromJson<String>(json['subject']),
      attendees: serializer.fromJson<String>(json['attendees']),
      minutes: serializer.fromJson<String>(json['minutes']),
      decisions: serializer.fromJson<String>(json['decisions']),
      nextDate: serializer.fromJson<String?>(json['nextDate']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'date': serializer.toJson<String>(date),
      'subject': serializer.toJson<String>(subject),
      'attendees': serializer.toJson<String>(attendees),
      'minutes': serializer.toJson<String>(minutes),
      'decisions': serializer.toJson<String>(decisions),
      'nextDate': serializer.toJson<String?>(nextDate),
      'status': serializer.toJson<String>(status),
    };
  }

  MeetingRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? date,
          String? subject,
          String? attendees,
          String? minutes,
          String? decisions,
          Value<String?> nextDate = const Value.absent(),
          String? status}) =>
      MeetingRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        date: date ?? this.date,
        subject: subject ?? this.subject,
        attendees: attendees ?? this.attendees,
        minutes: minutes ?? this.minutes,
        decisions: decisions ?? this.decisions,
        nextDate: nextDate.present ? nextDate.value : this.nextDate,
        status: status ?? this.status,
      );
  MeetingRow copyWithCompanion(MeetingsCompanion data) {
    return MeetingRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      date: data.date.present ? data.date.value : this.date,
      subject: data.subject.present ? data.subject.value : this.subject,
      attendees: data.attendees.present ? data.attendees.value : this.attendees,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      decisions: data.decisions.present ? data.decisions.value : this.decisions,
      nextDate: data.nextDate.present ? data.nextDate.value : this.nextDate,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeetingRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('subject: $subject, ')
          ..write('attendees: $attendees, ')
          ..write('minutes: $minutes, ')
          ..write('decisions: $decisions, ')
          ..write('nextDate: $nextDate, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      createdBy,
      createdAt,
      updatedAt,
      rev,
      seq,
      deletedAt,
      date,
      subject,
      attendees,
      minutes,
      decisions,
      nextDate,
      status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeetingRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.date == this.date &&
          other.subject == this.subject &&
          other.attendees == this.attendees &&
          other.minutes == this.minutes &&
          other.decisions == this.decisions &&
          other.nextDate == this.nextDate &&
          other.status == this.status);
}

class MeetingsCompanion extends UpdateCompanion<MeetingRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> date;
  final Value<String> subject;
  final Value<String> attendees;
  final Value<String> minutes;
  final Value<String> decisions;
  final Value<String?> nextDate;
  final Value<String> status;
  final Value<int> rowid;
  const MeetingsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.date = const Value.absent(),
    this.subject = const Value.absent(),
    this.attendees = const Value.absent(),
    this.minutes = const Value.absent(),
    this.decisions = const Value.absent(),
    this.nextDate = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeetingsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String date,
    required String subject,
    this.attendees = const Value.absent(),
    this.minutes = const Value.absent(),
    this.decisions = const Value.absent(),
    this.nextDate = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        date = Value(date),
        subject = Value(subject),
        status = Value(status);
  static Insertable<MeetingRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? date,
    Expression<String>? subject,
    Expression<String>? attendees,
    Expression<String>? minutes,
    Expression<String>? decisions,
    Expression<String>? nextDate,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (date != null) 'date': date,
      if (subject != null) 'subject': subject,
      if (attendees != null) 'attendees': attendees,
      if (minutes != null) 'minutes': minutes,
      if (decisions != null) 'decisions': decisions,
      if (nextDate != null) 'next_date': nextDate,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeetingsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? date,
      Value<String>? subject,
      Value<String>? attendees,
      Value<String>? minutes,
      Value<String>? decisions,
      Value<String?>? nextDate,
      Value<String>? status,
      Value<int>? rowid}) {
    return MeetingsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      date: date ?? this.date,
      subject: subject ?? this.subject,
      attendees: attendees ?? this.attendees,
      minutes: minutes ?? this.minutes,
      decisions: decisions ?? this.decisions,
      nextDate: nextDate ?? this.nextDate,
      status: status ?? this.status,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (attendees.present) {
      map['attendees'] = Variable<String>(attendees.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<String>(minutes.value);
    }
    if (decisions.present) {
      map['decisions'] = Variable<String>(decisions.value);
    }
    if (nextDate.present) {
      map['next_date'] = Variable<String>(nextDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('subject: $subject, ')
          ..write('attendees: $attendees, ')
          ..write('minutes: $minutes, ')
          ..write('decisions: $decisions, ')
          ..write('nextDate: $nextDate, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentsTable extends Comments
    with TableInfo<$CommentsTable, CommentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 36, maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
      'project_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES projects (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
      'rev', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
      'seq', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _parentTypeMeta =
      const VerificationMeta('parentType');
  @override
  late final GeneratedColumn<String> parentType = GeneratedColumn<String>(
      'parent_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
      'parent_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        createdBy,
        createdAt,
        updatedAt,
        rev,
        seq,
        deletedAt,
        parentType,
        parentId,
        body
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comments';
  @override
  VerificationContext validateIntegrity(Insertable<CommentRow> instance,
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
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
          _revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
          _seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('parent_type')) {
      context.handle(
          _parentTypeMeta,
          parentType.isAcceptableOrUnknown(
              data['parent_type']!, _parentTypeMeta));
    } else if (isInserting) {
      context.missing(_parentTypeMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    } else if (isInserting) {
      context.missing(_parentIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      rev: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      seq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      parentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_type'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_id'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
    );
  }

  @override
  $CommentsTable createAlias(String alias) {
    return $CommentsTable(attachedDatabase, alias);
  }
}

class CommentRow extends DataClass implements Insertable<CommentRow> {
  final String id;
  final String projectId;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  /// Counts the writes on this record; the base of conflict detection.
  final int rev;

  /// Position in the site's stream of changes; the base of synchronisation.
  final int seq;

  /// Set instead of deleting the row, so that devices learn about it.
  final String? deletedAt;
  final String parentType;
  final String parentId;
  final String body;
  const CommentRow(
      {required this.id,
      required this.projectId,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt,
      required this.rev,
      required this.seq,
      this.deletedAt,
      required this.parentType,
      required this.parentId,
      required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['rev'] = Variable<int>(rev);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['parent_type'] = Variable<String>(parentType);
    map['parent_id'] = Variable<String>(parentId);
    map['body'] = Variable<String>(body);
    return map;
  }

  CommentsCompanion toCompanion(bool nullToAbsent) {
    return CommentsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      seq: Value(seq),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      parentType: Value(parentType),
      parentId: Value(parentId),
      body: Value(body),
    );
  }

  factory CommentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      seq: serializer.fromJson<int>(json['seq']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      parentType: serializer.fromJson<String>(json['parentType']),
      parentId: serializer.fromJson<String>(json['parentId']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'seq': serializer.toJson<int>(seq),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'parentType': serializer.toJson<String>(parentType),
      'parentId': serializer.toJson<String>(parentId),
      'body': serializer.toJson<String>(body),
    };
  }

  CommentRow copyWith(
          {String? id,
          String? projectId,
          String? createdBy,
          String? createdAt,
          String? updatedAt,
          int? rev,
          int? seq,
          Value<String?> deletedAt = const Value.absent(),
          String? parentType,
          String? parentId,
          String? body}) =>
      CommentRow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        rev: rev ?? this.rev,
        seq: seq ?? this.seq,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        parentType: parentType ?? this.parentType,
        parentId: parentId ?? this.parentId,
        body: body ?? this.body,
      );
  CommentRow copyWithCompanion(CommentsCompanion data) {
    return CommentRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      seq: data.seq.present ? data.seq.value : this.seq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      parentType:
          data.parentType.present ? data.parentType.value : this.parentType,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('parentType: $parentType, ')
          ..write('parentId: $parentId, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, createdBy, createdAt,
      updatedAt, rev, seq, deletedAt, parentType, parentId, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.seq == this.seq &&
          other.deletedAt == this.deletedAt &&
          other.parentType == this.parentType &&
          other.parentId == this.parentId &&
          other.body == this.body);
}

class CommentsCompanion extends UpdateCompanion<CommentRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> createdBy;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rev;
  final Value<int> seq;
  final Value<String?> deletedAt;
  final Value<String> parentType;
  final Value<String> parentId;
  final Value<String> body;
  final Value<int> rowid;
  const CommentsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.seq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.parentType = const Value.absent(),
    this.parentId = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentsCompanion.insert({
    required String id,
    required String projectId,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
    required int rev,
    required int seq,
    this.deletedAt = const Value.absent(),
    required String parentType,
    required String parentId,
    required String body,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        projectId = Value(projectId),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        rev = Value(rev),
        seq = Value(seq),
        parentType = Value(parentType),
        parentId = Value(parentId),
        body = Value(body);
  static Insertable<CommentRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rev,
    Expression<int>? seq,
    Expression<String>? deletedAt,
    Expression<String>? parentType,
    Expression<String>? parentId,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (seq != null) 'seq': seq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (parentType != null) 'parent_type': parentType,
      if (parentId != null) 'parent_id': parentId,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? projectId,
      Value<String>? createdBy,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rev,
      Value<int>? seq,
      Value<String?>? deletedAt,
      Value<String>? parentType,
      Value<String>? parentId,
      Value<String>? body,
      Value<int>? rowid}) {
    return CommentsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      seq: seq ?? this.seq,
      deletedAt: deletedAt ?? this.deletedAt,
      parentType: parentType ?? this.parentType,
      parentId: parentId ?? this.parentId,
      body: body ?? this.body,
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
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (parentType.present) {
      map['parent_type'] = Variable<String>(parentType.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('seq: $seq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('parentType: $parentType, ')
          ..write('parentId: $parentId, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ServerDatabase extends GeneratedDatabase {
  _$ServerDatabase(QueryExecutor e) : super(e);
  late final $UsersTable users = $UsersTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $MembersTable members = $MembersTable(this);
  late final $InvitationsTable invitations = $InvitationsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $InterventionsTable interventions = $InterventionsTable(this);
  late final $StoredFilesTable storedFiles = $StoredFilesTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $ObservationsTable observations = $ObservationsTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $ChangesTable changes = $ChangesTable(this);
  late final $AppliedOperationsTable appliedOperations =
      $AppliedOperationsTable(this);
  late final $DocumentVersionsTable documentVersions =
      $DocumentVersionsTable(this);
  late final $CorrectiveActionsTable correctiveActions =
      $CorrectiveActionsTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  late final $VisitsTable visits = $VisitsTable(this);
  late final $MeetingsTable meetings = $MeetingsTable(this);
  late final $CommentsTable comments = $CommentsTable(this);
  late final Index membersSync = Index(
      'members_sync', 'CREATE INDEX members_sync ON members (project_id, seq)');
  late final Index tasksSync =
      Index('tasks_sync', 'CREATE INDEX tasks_sync ON tasks (project_id, seq)');
  late final Index interventionsSync = Index('interventions_sync',
      'CREATE INDEX interventions_sync ON interventions (project_id, seq)');
  late final Index documentsSync = Index('documents_sync',
      'CREATE INDEX documents_sync ON documents (project_id, seq)');
  late final Index observationsSync = Index('observations_sync',
      'CREATE INDEX observations_sync ON observations (project_id, seq)');
  late final Index notificationsUser = Index('notifications_user',
      'CREATE INDEX notifications_user ON notifications (user_id, created_at)');
  late final Index changesEntity = Index('changes_entity',
      'CREATE INDEX changes_entity ON changes (entity_id, rev)');
  late final Index changesProject = Index('changes_project',
      'CREATE INDEX changes_project ON changes (project_id, id)');
  late final Index documentVersionsSync = Index('document_versions_sync',
      'CREATE INDEX document_versions_sync ON document_versions (project_id, seq)');
  late final Index correctiveActionsSync = Index('corrective_actions_sync',
      'CREATE INDEX corrective_actions_sync ON corrective_actions (project_id, seq)');
  late final Index journalEntriesSync = Index('journal_entries_sync',
      'CREATE INDEX journal_entries_sync ON journal_entries (project_id, seq)');
  late final Index photosSync = Index(
      'photos_sync', 'CREATE INDEX photos_sync ON photos (project_id, seq)');
  late final Index visitsSync = Index(
      'visits_sync', 'CREATE INDEX visits_sync ON visits (project_id, seq)');
  late final Index meetingsSync = Index('meetings_sync',
      'CREATE INDEX meetings_sync ON meetings (project_id, seq)');
  late final Index commentsSync = Index('comments_sync',
      'CREATE INDEX comments_sync ON comments (project_id, seq)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        users,
        sessions,
        projects,
        members,
        invitations,
        tasks,
        interventions,
        storedFiles,
        documents,
        observations,
        notifications,
        changes,
        appliedOperations,
        documentVersions,
        correctiveActions,
        journalEntries,
        photos,
        visits,
        meetings,
        comments,
        membersSync,
        tasksSync,
        interventionsSync,
        documentsSync,
        observationsSync,
        notificationsUser,
        changesEntity,
        changesProject,
        documentVersionsSync,
        correctiveActionsSync,
        journalEntriesSync,
        photosSync,
        visitsSync,
        meetingsSync,
        commentsSync
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('members', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('invitations', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('tasks', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('interventions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('files', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('documents', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('observations', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('notifications', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('notifications', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('changes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('applied_operations', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('document_versions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('documents',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('document_versions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('corrective_actions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('observations',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('corrective_actions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('journal_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('photos', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('visits', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('meetings', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('projects',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('comments', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}
