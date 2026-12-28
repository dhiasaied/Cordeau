/// Every enum value is stored and sent by its [Enum.name]; `label` is the
/// French text shown to people.
library;

abstract interface class Labelled {
  String get label;
}

enum Role implements Labelled {
  maitreOuvrage("Maître d'ouvrage", 'MOA'),
  architecte('Architecte', 'ARC'),
  bureauEtudes("Bureau d'études", 'BET'),
  entreprise('Entreprise', 'ENT');

  const Role(this.label, this.code);
  @override
  final String label;
  final String code;
}

enum ProjectStatus implements Labelled {
  preparation('En préparation'),
  enCours('En cours'),
  reception('En réception'),
  clos('Clos');

  const ProjectStatus(this.label);
  @override
  final String label;
}

enum TaskStatus implements Labelled {
  aFaire('À faire'),
  enCours('En cours'),
  bloquee('Bloquée'),
  aValider('À valider'),
  terminee('Terminée');

  const TaskStatus(this.label);
  @override
  final String label;
}

enum Priority implements Labelled {
  basse('Basse'),
  normale('Normale'),
  haute('Haute'),
  critique('Critique');

  const Priority(this.label);
  @override
  final String label;
}

enum InterventionStatus implements Labelled {
  planifiee('Planifiée'),
  confirmee('Confirmée'),
  enCours('En cours'),
  terminee('Terminée'),
  annulee('Annulée');

  const InterventionStatus(this.label);
  @override
  final String label;
}

enum DocumentCategory implements Labelled {
  plan('Plan'),
  noteCalcul('Note de calcul'),
  ficheTechnique('Fiche technique'),
  contrat('Contrat'),
  doe('DOE'),
  autre('Autre');

  const DocumentCategory(this.label);
  @override
  final String label;
}

enum Visa implements Labelled {
  enAttente('En attente de visa'),
  approuve('Approuvé'),
  approuveReserves('Approuvé avec réserves'),
  refuse('Refusé');

  const Visa(this.label);
  @override
  final String label;
}

enum ObservationCategory implements Labelled {
  qualite('Qualité'),
  securite('Sécurité'),
  conformite('Conformité au plan'),
  coordination('Coordination'),
  autre('Autre');

  const ObservationCategory(this.label);
  @override
  final String label;
}

enum Severity implements Labelled {
  mineure('Mineure'),
  majeure('Majeure'),
  critique('Critique');

  const Severity(this.label);
  @override
  final String label;
}

enum ObservationStatus implements Labelled {
  ouverte('Ouverte'),
  enTraitement('En traitement'),
  aVerifier('À vérifier'),
  cloturee('Clôturée');

  const ObservationStatus(this.label);
  @override
  final String label;
}

enum ActionStatus implements Labelled {
  aRealiser('À réaliser'),
  realisee('Réalisée'),
  validee('Validée'),
  refusee('Refusée');

  const ActionStatus(this.label);
  @override
  final String label;
}

enum Weather implements Labelled {
  soleil('Ensoleillé'),
  nuageux('Nuageux'),
  pluie('Pluie'),
  orage('Orage'),
  vent('Vent fort'),
  neige('Neige ou gel');

  const Weather(this.label);
  @override
  final String label;
}

enum VisitStatus implements Labelled {
  planifiee('Planifiée'),
  effectuee('Effectuée');

  const VisitStatus(this.label);
  @override
  final String label;
}

enum MeetingStatus implements Labelled {
  brouillon('Brouillon'),
  diffuse('Diffusé');

  const MeetingStatus(this.label);
  @override
  final String label;
}

/// The value of [values] called [name], or [fallback] when a newer server
/// sends a value this version does not know.
T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
