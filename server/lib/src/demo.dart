import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'app.dart';
import 'services/auth_service.dart';

/// Password of the four demonstration accounts. Never seed a real server.
const demoPassword = 'tendre le cordeau';

/// Fills an empty server with a fictional site, by going through the same
/// services as the app, so the sample obeys every rule.
class DemoSite {
  DemoSite(this.app, this.assets);
  final CordeauApp app;
  final Directory assets;
  late final String site;

  static String _id() => const Uuid().v4();

  Future<Caller> _account(String name, String company, String email) async {
    final session = await app.auth.register({
      'name': name,
      'company': company,
      'email': email,
      'password': demoPassword,
      'deviceId': _id(),
    });
    return app.auth.authenticate('Bearer ${session['accessToken']}');
  }

  Future<Json> _write(Caller who, OperationKind kind, EntityType type,
      String id, Json data, int rev) async {
    final outcome = await app.mutations.apply(
        who,
        Operation(
            id: _id(),
            kind: kind,
            type: type,
            entityId: id,
            projectId: site,
            baseRev: rev,
            data: data));
    if (!outcome.succeeded) {
      throw StateError('${type.name}: ${outcome.message} ${outcome.errors}');
    }
    return outcome.row!;
  }

  Future<Json> create(Caller who, EntityType type, Json data) =>
      _write(who, OperationKind.create, type, _id(), data, 0);

  Future<Json> change(Caller who, EntityType type, Json row, Json data) =>
      _write(who, OperationKind.update, type, row['id'] as String, data,
          row['rev'] as int);

  Future<String> upload(Caller who, String asset) async {
    final id = _id();
    await app.files.receive(who, site, id, asset,
        File(p.join(assets.path, 'demo', asset)).openRead());
    return id;
  }

  String day(int offset) {
    final now = app.clock();
    return dayString(DateTime(now.year, now.month, now.day + offset));
  }

  Future<void> fill() async {
    final olivia = await _account(
        'Olivia Marchetti', 'Ville de Saint-Aubin', 'olivia@cordeau.example');
    final arthur = await _account(
        'Arthur Delmas', 'Atelier Delmas', 'arthur@cordeau.example');
    final basma = await _account(
        'Basma Trabelsi', 'BET Portance', 'basma@cordeau.example');
    final enzo = await _account(
        'Enzo Ferrand', 'Ferrand Construction', 'enzo@cordeau.example');

    final project = await app.projects.create(olivia, {
      'name': 'Médiathèque des Tilleuls',
      'reference': 'MED-24',
      'address': '14 allée des Tilleuls, Saint-Aubin',
      'description':
          'Construction d\'une médiathèque de 716 m² sur deux niveaux, structure béton et façade bois.',
      'startDate': day(-96),
      'endDate': day(212),
      'role': Role.maitreOuvrage.name,
    });
    site = project['id'] as String;
    for (final (guest, role, lot) in [
      (arthur, Role.architecte, 'Maîtrise d\'œuvre'),
      (basma, Role.bureauEtudes, 'Structure'),
      (enzo, Role.entreprise, 'Gros œuvre'),
    ]) {
      final invitation = await app.projects.invite(olivia, site,
          {'email': guest.user.email, 'role': role.name, 'lot': lot});
      await app.projects.accept(guest, {'code': invitation['code']});
    }

    Future<Json> task(Caller author, Caller doer, String title, String lot,
            String zone, int due, Priority priority,
            [String notes = '']) =>
        create(author, EntityType.task, {
          'title': title,
          'lot': lot,
          'zone': zone,
          'assigneeId': doer.id,
          'dueDate': day(due),
          'priority': priority.name,
          'description': notes,
        });
    Future<Json> move(Caller who, Json row, TaskStatus status,
            [Json more = const {}]) =>
        change(who, EntityType.task, row, {'status': status.name, ...more});

    for (final (title, zone) in [
      ('Terrassement et fouilles', 'Emprise du bâtiment'),
      ('Fondations et longrines', 'Files A à F'),
      ('Élévation des voiles RDC', 'RDC'),
    ]) {
      var row = await task(
          arthur, enzo, title, 'Gros œuvre', zone, -20, Priority.normale);
      row = await move(enzo, row, TaskStatus.enCours);
      row = await move(enzo, row, TaskStatus.aValider);
      await move(arthur, row, TaskStatus.terminee);
    }
    var slab = await task(
        arthur,
        enzo,
        'Couler le plancher haut du RDC',
        'Gros œuvre',
        'RDC, trames D1 à D9',
        2,
        Priority.critique,
        'Béton C30/37, réception des aciers avant coulage. Prévenir le bureau d\'études la veille.');
    slab = await move(enzo, slab, TaskStatus.enCours);
    slab = await change(enzo, EntityType.task, slab, {'progress': 65});
    final stairs = await task(arthur, enzo, 'Poser l\'escalier préfabriqué',
        'Gros œuvre', 'Cage d\'escalier', -2, Priority.haute);
    await move(enzo, await move(enzo, stairs, TaskStatus.enCours),
        TaskStatus.bloquee, {
      'blockedReason': 'Livraison repoussée par l\'usine de préfabrication.',
    });
    await move(
        enzo,
        await move(
            enzo,
            await task(basma, enzo, 'Ferraillage des poutres file C',
                'Gros œuvre', 'RDC, file C', 0, Priority.haute),
            TaskStatus.enCours),
        TaskStatus.aValider);
    await move(
        basma,
        await task(arthur, basma, 'Note de calcul de la charpente',
            'Charpente bois', 'Toiture', 6, Priority.normale),
        TaskStatus.enCours);
    await task(arthur, enzo, 'Réserver les passages de gaines', 'Gros œuvre',
        'Niveau 1', 12, Priority.normale);
    await task(olivia, arthur, 'Arrêter la teinte du bardage', 'Façade',
        'Façade sud', 9, Priority.basse);

    Future<void> plan(Caller author, Caller doer, String title, int from,
        int to, InterventionStatus status) async {
      final row = await create(author, EntityType.intervention, {
        'title': title,
        'assigneeId': doer.id,
        'startDate': day(from),
        'endDate': day(to),
      });
      if (status != InterventionStatus.planifiee) {
        await change(
            author, EntityType.intervention, row, {'status': status.name});
      }
    }

    await plan(enzo, enzo, 'Coffrage du plancher haut', -3, 1,
        InterventionStatus.enCours);
    await plan(basma, basma, 'Réception des aciers', 1, 1,
        InterventionStatus.confirmee);
    await plan(enzo, enzo, 'Coulage par pompe à béton', 2, 2,
        InterventionStatus.confirmee);
    await plan(arthur, enzo, 'Décoffrage et étaiement', 5, 9,
        InterventionStatus.planifiee);

    final ground = await create(arthur, EntityType.document, {
      'title': 'Plan de niveau RDC',
      'category': DocumentCategory.plan.name,
      'lot': 'Architecture',
      'fileId': await upload(arthur, 'plan-rdc.png'),
    });
    await create(basma, EntityType.document, {
      'title': 'Coffrage plancher haut RDC',
      'category': DocumentCategory.plan.name,
      'lot': 'Structure',
      'fileId': await upload(basma, 'plan-coffrage.png'),
    });

    final crack = await create(arthur, EntityType.observation, {
      'title': 'Fissure à l\'angle de la baie',
      'description':
          'Fissure oblique d\'environ 40 cm au départ de l\'angle supérieur. À surveiller avant l\'enduit.',
      'severity': Severity.majeure.name,
      'category': ObservationCategory.qualite.name,
      'zone': 'Salle de lecture',
      'assigneeId': enzo.id,
      'dueDate': day(4),
      'documentId': ground['id'],
      'pinX': .37,
      'pinY': .135,
    });
    await create(basma, EntityType.observation, {
      'title': 'Garde-corps absent en rive de plancher',
      'description': 'Aucune protection collective côté escalier.',
      'severity': Severity.critique.name,
      'category': ObservationCategory.securite.name,
      'zone': 'Cage d\'escalier',
      'assigneeId': enzo.id,
      'dueDate': day(0),
      'documentId': ground['id'],
      'pinX': .872,
      'pinY': .55,
    });
    await create(enzo, EntityType.observation, {
      'title': 'Réservation manquante au droit de la file 3',
      'severity': Severity.mineure.name,
      'category': ObservationCategory.coordination.name,
      'zone': 'RDC',
    });
    await _fieldRecords(olivia, arthur, basma, enzo, crack, ground);
    await app.notifier.sendReminders();
  }

  /// What people write down on site, and what follows from it.
  Future<void> _fieldRecords(Caller olivia, Caller arthur, Caller basma,
      Caller enzo, Json observation, Json document) async {
    final version = await create(arthur, EntityType.documentVersion, {
      'documentId': document['id'],
      'fileId': await upload(arthur, 'plan-rdc.png'),
      'indice': 'B',
      'note': 'Studio son agrandi, porte de la réserve déplacée.',
    });
    await change(basma, EntityType.documentVersion, version, {
      'visa': Visa.approuveReserves.name,
      'visaNote': 'Vérifier la trémie de la file E avant exécution.',
    });

    final action = await create(arthur, EntityType.correctiveAction, {
      'observationId': observation['id'],
      'description': 'Poser un témoin de fissure et relever l\'ouverture',
      'assigneeId': enzo.id,
      'dueDate': day(3),
    });
    await change(enzo, EntityType.correctiveAction, action, {
      'status': ActionStatus.realisee.name,
      'resultNote': 'Témoin posé ce matin, ouverture relevée : 0,2 mm.',
    });
    await create(arthur, EntityType.correctiveAction, {
      'observationId': observation['id'],
      'description': 'Renforcer l\'angle avec une armature d\'enduit',
      'assigneeId': enzo.id,
      'dueDate': day(6),
    });

    await create(enzo, EntityType.journalEntry, {
      'date': day(-1),
      'weather': Weather.nuageux.name,
      'temperature': 14,
      'workforce': 9,
      'workDone':
          'Coffrage des trames D1 à D6 terminé. Étaiement contrôlé file B.\nFerraillage des poutres de la file C.',
      'deliveries': '4,2 t d\'aciers HA, bons rangés au bureau de chantier.',
    });
    await create(enzo, EntityType.journalEntry, {
      'date': day(-2),
      'weather': Weather.pluie.name,
      'temperature': 11,
      'workforce': 7,
      'workDone': 'Pose des étais et des bastaings, trames D1 à D4.',
      'incidents': 'Arrêt de la grue de 10 h à 11 h 30 à cause du vent.',
    });

    final visit = await create(arthur, EntityType.visit, {
      'date': day(-1),
      'purpose': 'Contrôle avant coulage',
      'attendees': 'Arthur Delmas, Basma Trabelsi, Enzo Ferrand',
    });
    await change(arthur, EntityType.visit, visit, {
      'status': VisitStatus.effectuee.name,
      'findings':
          'Enrobages conformes sur les trames D1 à D6. Reprendre les cales de la trame D7.',
    });
    await create(olivia, EntityType.visit, {
      'date': day(7),
      'purpose': 'Visite avec les élus',
      'attendees': 'Olivia Marchetti, Arthur Delmas',
    });

    final meeting = await create(arthur, EntityType.meeting, {
      'date': day(-5),
      'subject': 'Réunion de chantier n° 14',
      'attendees': 'Tous les intervenants',
      'minutes':
          'Point sur le plancher haut du RDC et sur la livraison de l\'escalier.\nLa façade bois sera préfabriquée en atelier.',
      'decisions':
          'Coulage maintenu en fin de semaine.\nNouvelle date d\'escalier demandée à l\'usine.',
      'nextDate': day(2),
    });
    await change(arthur, EntityType.meeting, meeting,
        {'status': MeetingStatus.diffuse.name});

    Future<void> say(Caller who, String text) =>
        create(who, EntityType.comment, {
          'parentType': EntityType.observation.name,
          'parentId': observation['id'],
          'body': text,
        });
    await say(basma,
        'Fissure de retrait à première vue. Je confirme après une semaine de relevés.');
    await say(enzo, 'Bien noté, prochain relevé lundi matin.');
  }
}
