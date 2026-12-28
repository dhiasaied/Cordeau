import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';
import 'errors.dart';
import 'notifier.dart';
import 'passwords.dart';

/// Opening sites, and who belongs to them.
class ProjectService {
  ProjectService(this.db, this.store, this.notifier, this.auth);

  static const invitationLifetime = Duration(days: 14);

  final ServerDatabase db;
  final EntityStore store;
  final Notifier notifier;
  final AuthService auth;

  /// The caller's rights on a site. Unknown sites and sites of other people
  /// give the same answer.
  Future<Access> accessOf(String userId, String projectId) async {
    final member = await _member(userId, projectId);
    if (member == null)
      throw const ApiException.notFound('Chantier introuvable.');
    return Access(
        userId: userId,
        role: enumByName(Role.values, member.role, Role.entreprise));
  }

  Future<MemberRow?> _member(String userId, String projectId) =>
      (db.select(db.members).join([
        innerJoin(db.projects, db.projects.id.equalsExp(db.members.projectId),
            useColumns: false),
      ])
            ..where(db.members.userId.equals(userId) &
                db.members.projectId.equals(projectId) &
                db.members.deletedAt.isNull() &
                db.projects.deletedAt.isNull()))
          .map((row) => row.readTable(db.members))
          .getSingleOrNull();

  Future<Json> create(Caller caller, Json body) async {
    final data = {...body};
    final id = data.remove('id') ?? const Uuid().v4();
    final roleName = data.remove('role');
    final lot = readLine(data.remove('lot'), 'lot');
    final errors = validateFields(EntityType.project, data, creating: true)
      ..addAll(validateRecord(EntityType.project, data));
    final role = founderRoles.where((r) => r.name == roleName).firstOrNull;
    if (role == null) {
      errors['role'] =
          "Un chantier est ouvert par le maître d'ouvrage ou l'architecte.";
    }
    if (!isUuid(id)) errors['id'] = 'Identifiant invalide.';
    if (errors.isNotEmpty) {
      throw ApiException.invalid(errors.values.first, fields: errors);
    }
    return db.transaction(() async {
      if (await store.find(EntityType.project, id as String,
              includeDeleted: true) !=
          null) {
        throw const ApiException.invalid('Ce chantier existe déjà.');
      }
      await store.insert(
          EntityType.project, id, id, data, caller.id, caller.deviceId);
      await _join(id, caller.id, caller.id, role!, lot, caller.deviceId);
      return (await store.find(EntityType.project, id))!;
    });
  }

  Future<void> _join(String projectId, String userId, String invitedBy,
      Role role, String lot, String deviceId) async {
    final former = await (db.select(db.members)
          ..where(
              (m) => m.projectId.equals(projectId) & m.userId.equals(userId)))
        .getSingleOrNull();
    final fields = {'role': role.name, 'lot': lot};
    if (former == null) {
      await store.insert(EntityType.member, const Uuid().v4(), projectId,
          {...fields, 'userId': userId}, invitedBy, deviceId);
    } else {
      await store.update(EntityType.member, former.toJson(),
          {...fields, 'deletedAt': null}, invitedBy, deviceId);
    }
  }

  Future<Json> invite(Caller caller, String projectId, Json body) async {
    final access = await accessOf(caller.id, projectId);
    final role = Role.values.where((r) => r.name == body['role']).firstOrNull;
    if (role == null || !invitableRoles(access.role).contains(role)) {
      throw const ApiException.forbidden(
          'Votre rôle ne permet pas cette invitation.');
    }
    final email = readEmail(body['email']);
    final lot = readLine(body['lot'], 'lot');
    final already = await (db.select(db.members).join([
      innerJoin(db.users, db.users.id.equalsExp(db.members.userId)),
    ])
          ..where(db.members.projectId.equals(projectId) &
              db.members.deletedAt.isNull() &
              db.users.email.equals(email)))
        .get();
    if (already.isNotEmpty) {
      throw const ApiException.invalid(
          'Cette personne participe déjà au chantier.',
          fields: {'email': 'Cette personne participe déjà au chantier.'});
    }
    final code = newInvitationCode();
    final now = auth.clock();
    final invitation = InvitationRow(
      id: const Uuid().v4(),
      projectId: projectId,
      email: email,
      role: role.name,
      lot: lot,
      codeHash: hashToken(code),
      createdBy: caller.id,
      createdAt: now.iso,
      expiresAt: now.add(invitationLifetime).iso,
    );
    await db.transaction(() async {
      // A new code replaces the one sent before.
      await (db.delete(db.invitations)
            ..where((i) =>
                i.projectId.equals(projectId) &
                i.email.equals(email) &
                i.acceptedAt.isNull()))
          .go();
      await db.into(db.invitations).insert(invitation);
    });
    // The only time the code is readable.
    return {..._invitationJson(invitation), 'code': code};
  }

  Json _invitationJson(InvitationRow row) => row.toJson()..remove('codeHash');

  Future<List<Json>> pendingInvitations(Caller caller, String projectId) async {
    final access = await accessOf(caller.id, projectId);
    if (!access.can(Permission.memberInvite)) {
      throw const ApiException.forbidden();
    }
    final rows = await (db.select(db.invitations)
          ..where((i) =>
              i.projectId.equals(projectId) &
              i.acceptedAt.isNull() &
              i.expiresAt.isBiggerThanValue(auth.clock().iso))
          ..orderBy([(i) => OrderingTerm.desc(i.createdAt)]))
        .get();
    return rows.map(_invitationJson).toList();
  }

  Future<void> revokeInvitation(
      Caller caller, String projectId, String id) async {
    final access = await accessOf(caller.id, projectId);
    if (!access.can(Permission.memberInvite)) {
      throw const ApiException.forbidden();
    }
    final removed = await (db.delete(db.invitations)
          ..where((i) =>
              i.id.equals(id) &
              i.projectId.equals(projectId) &
              i.acceptedAt.isNull()))
        .go();
    if (removed == 0) throw const ApiException.notFound();
  }

  /// Joins a site. The code alone is not enough: it must have been written
  /// for the account's own address.
  Future<Json> accept(Caller caller, Json body) async {
    auth.limit('invitation:${caller.id}', 10);
    final code = body['code'];
    if (code is! String) throw const ApiException.invalid('Code invalide.');
    final now = auth.clock().iso;
    return db.transaction(() async {
      final invitation = await (db.select(db.invitations)
            ..where((i) =>
                i.codeHash.equals(hashToken(normaliseCode(code))) &
                i.acceptedAt.isNull() &
                i.expiresAt.isBiggerThanValue(now)))
          .getSingleOrNull();
      if (invitation == null || invitation.email != caller.user.email) {
        throw const ApiException.invalid(
            "Ce code n'est pas valable pour votre adresse e-mail, ou il a expiré.",
            fields: {'code': 'Code non reconnu.'});
      }
      await db
          .update(db.invitations)
          .replace(invitation.copyWith(acceptedAt: Value(now)));
      await _join(
          invitation.projectId,
          caller.id,
          invitation.createdBy,
          enumByName(Role.values, invitation.role, Role.entreprise),
          invitation.lot,
          caller.deviceId);
      final project =
          await store.find(EntityType.project, invitation.projectId);
      if (project == null) {
        throw const ApiException.notFound('Chantier introuvable.');
      }
      await notifier.memberJoined(caller, project, invitation.role);
      return project;
    });
  }

  /// Leaves other people's copies of a profile up to date on their sites.
  Future<void> updateProfile(Caller caller, Json body) async {
    final changes = UsersCompanion(
      name: Value(readLine(body['name'], 'name', required: true)),
      company: Value(readLine(body['company'], 'company')),
      phone: Value(readLine(body['phone'], 'phone')),
    );
    await db.transaction(() async {
      await (db.update(db.users)..where((u) => u.id.equals(caller.id)))
          .write(changes);
      final memberships = await (db.select(db.members)
            ..where((m) => m.userId.equals(caller.id)))
          .get();
      for (final row in memberships) {
        // Moves only the sync position: the membership itself is unchanged.
        await db.customStatement(
            'UPDATE projects SET last_seq = last_seq + 1 WHERE id = ?',
            [row.projectId]);
        await db.customStatement(
            'UPDATE members SET seq = (SELECT last_seq FROM projects WHERE id = ?) WHERE id = ?',
            [row.projectId, row.id]);
      }
    });
  }
}
