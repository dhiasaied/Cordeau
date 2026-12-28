import 'enums.dart';

/// How far a permission reaches.
enum Scope {
  /// Never allowed.
  none,

  /// Allowed on the items the person created or was given.
  /// `Access.isOwn` says which of the two applies to each permission.
  own,

  /// Allowed on every item of the site.
  all,
}

enum Permission {
  projectEdit('Modifier la fiche du chantier'),
  memberInvite('Inviter des intervenants'),
  memberManage('Changer un rôle, retirer un intervenant'),
  taskCreate('Créer une tâche'),
  taskEdit('Modifier ou supprimer une tâche'),
  taskProgress("Mettre à jour le statut et l'avancement"),
  taskValidate("Valider ou refuser l'achèvement"),
  scheduleManage('Gérer les interventions du planning'),
  documentUpload('Déposer un document'),
  documentRevise('Publier une nouvelle version, archiver'),
  documentVisa('Donner un visa sur une version'),
  contractView('Consulter les contrats'),
  observationCreate('Créer une observation'),
  observationEdit('Modifier ou traiter une observation'),
  observationClose('Clôturer une observation'),
  actionCreate('Demander une action corrective'),
  actionPerform('Déclarer une action réalisée'),
  actionValidate('Valider une action corrective'),
  journalWrite('Écrire dans le journal de chantier'),
  journalEdit('Corriger une page du journal'),
  photoAdd('Ajouter une photo'),
  photoEdit('Modifier ou supprimer une photo'),
  visitManage('Organiser les visites'),
  meetingManage('Rédiger les comptes rendus'),
  comment('Participer aux discussions'),
  reportGenerate('Générer un rapport PDF'),
  historyView("Consulter l'historique");

  const Permission(this.label);
  final String label;
}

const _no = Scope.none;
const _own = Scope.own;
const _all = Scope.all;

/// The permission matrix. The server enforces it on every request; the app
/// reads the same table only to hide what would be refused.
///
/// Columns: maître d'ouvrage, architecte, bureau d'études, entreprise.
const Map<Permission, List<Scope>> permissionMatrix = {
  Permission.projectEdit: [_all, _all, _no, _no],
  Permission.memberInvite: [_all, _all, _no, _no],
  Permission.memberManage: [_all, _no, _no, _no],
  Permission.taskCreate: [_all, _all, _all, _no],
  Permission.taskEdit: [_all, _all, _own, _no],
  Permission.taskProgress: [_own, _all, _own, _own],
  Permission.taskValidate: [_all, _all, _own, _no],
  Permission.scheduleManage: [_all, _all, _own, _own],
  Permission.documentUpload: [_all, _all, _all, _all],
  Permission.documentRevise: [_all, _all, _own, _own],
  Permission.documentVisa: [_no, _all, _all, _no],
  Permission.contractView: [_all, _all, _no, _no],
  Permission.observationCreate: [_all, _all, _all, _all],
  Permission.observationEdit: [_own, _all, _own, _own],
  Permission.observationClose: [_all, _all, _own, _no],
  Permission.actionCreate: [_all, _all, _all, _no],
  Permission.actionPerform: [_own, _all, _own, _own],
  Permission.actionValidate: [_all, _all, _own, _no],
  Permission.journalWrite: [_no, _all, _all, _all],
  Permission.journalEdit: [_no, _own, _own, _own],
  Permission.photoAdd: [_all, _all, _all, _all],
  Permission.photoEdit: [_own, _all, _own, _own],
  Permission.visitManage: [_all, _all, _own, _no],
  Permission.meetingManage: [_all, _all, _no, _no],
  Permission.comment: [_all, _all, _all, _all],
  Permission.reportGenerate: [_all, _all, _all, _no],
  Permission.historyView: [_all, _all, _all, _all],
};

Scope scopeOf(Role role, Permission permission) =>
    permissionMatrix[permission]![role.index];

/// Roles that a person holding [inviter] may give in an invitation. An
/// architect brings in the technical participants, not the client side.
List<Role> invitableRoles(Role inviter) => switch (inviter) {
      Role.maitreOuvrage => Role.values,
      Role.architecte => const [Role.bureauEtudes, Role.entreprise],
      _ => const [],
    };

/// Roles somebody may take when opening a new site.
const founderRoles = [Role.maitreOuvrage, Role.architecte];
