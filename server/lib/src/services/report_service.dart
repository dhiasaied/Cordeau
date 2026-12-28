import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../db/database.dart';
import 'auth_service.dart';
import 'entity_store.dart';
import 'errors.dart';
import 'project_service.dart';
import 'storage.dart';

/// Everything a report shows, gathered before the drawing isolate starts.
class _Material {
  _Material({
    required this.project,
    required this.from,
    required this.to,
    required this.today,
    required this.author,
    required this.names,
    required this.members,
    required this.tasks,
    required this.interventions,
    required this.observations,
    required this.actions,
    required this.journal,
    required this.visits,
    required this.meetings,
    required this.photos,
    required this.fonts,
  });
  final Project project;
  final String from;
  final String to;
  final DateTime today;
  final String author;
  final Map<String, String> names;
  final List<Member> members;
  final List<Task> tasks;
  final List<Intervention> interventions;
  final List<Observation> observations;
  final List<CorrectiveAction> actions;
  final List<JournalEntry> journal;
  final List<Visit> visits;
  final List<Meeting> meetings;
  final List<(Photo, Uint8List)> photos;
  final List<Uint8List> fonts;

  String name(String? id) => id == null ? 'Non attribué' : names[id] ?? '';
}

/// Writes the state of a site over a period as a PDF, for people who do not
/// use the app and for the archives.
class ReportService {
  ReportService(this.db, this.store, this.projects, this.storage,
      {Directory? assets})
      : assets = assets ?? Directory('assets');

  static const _maxPhotos = 12;
  static const _maxPhotoBytes = 6 * 1024 * 1024;

  final ServerDatabase db;
  final EntityStore store;
  final ProjectService projects;
  final FileStorage storage;
  final Directory assets;

  Future<Uint8List> build(
      Caller caller, String projectId, String? from, String? to) async {
    final access = await projects.accessOf(caller.id, projectId);
    if (!access.can(Permission.reportGenerate)) {
      throw const ApiException.forbidden();
    }
    final now = store.clock();
    final end = to ?? dayString(now);
    final start =
        from ?? dayString(DateTime(now.year, now.month, now.day - 30));
    for (final day in [start, end]) {
      if (validateFields(EntityType.visit, {'date': day}, creating: false)
          .isNotEmpty) {
        throw const ApiException.invalid('Période invalide.');
      }
    }
    if (end.compareTo(start) < 0) {
      throw const ApiException.invalid('La fin doit suivre le début.');
    }
    bool within(String day) =>
        day.compareTo(start) >= 0 && day.compareTo(end) <= 0;

    final users = {
      for (final user in await db.select(db.users).get()) user.id: user,
    };
    Future<List<T>> all<T>(EntityType type, T Function(Json) of) async =>
        (await store.list(type, projectId)).map(of).toList();

    final photos = <(Photo, Uint8List)>[];
    for (final photo in (await all(EntityType.photo, Photo.new)).reversed) {
      if (photos.length == _maxPhotos) break;
      if (!within(dayString(photo.takenAt))) continue;
      final file = storage.fileFor(photo.fileId);
      if (!file.existsSync() || file.lengthSync() > _maxPhotoBytes) continue;
      final bytes = await file.readAsBytes();
      // The PDF library reads JPEG and PNG.
      if (bytes.length > 2 &&
          (bytes[0] == 0xFF && bytes[1] == 0xD8 ||
              bytes[0] == 0x89 && bytes[1] == 0x50)) {
        photos.add((photo, bytes));
      }
    }

    final material = _Material(
      project: Project((await store.find(EntityType.project, projectId))!),
      from: start,
      to: end,
      today: now,
      author: caller.user.name,
      names: {for (final u in users.values) u.id: u.name},
      members: [
        for (final row in await store.list(EntityType.member, projectId))
          Member({
            ...row,
            'userName': users[row['userId']]?.name,
            'userCompany': users[row['userId']]?.company,
          }),
      ],
      tasks: await all(EntityType.task, Task.new),
      interventions: (await all(EntityType.intervention, Intervention.new))
          .where((i) =>
              dayString(i.startDate).compareTo(end) <= 0 &&
              dayString(i.endDate).compareTo(start) >= 0)
          .toList(),
      observations: (await all(EntityType.observation, Observation.new))
          .where((o) =>
              o.status != ObservationStatus.cloturee ||
              within(dayString(o.updatedAt)))
          .toList(),
      actions: await all(EntityType.correctiveAction, CorrectiveAction.new),
      journal: (await all(EntityType.journalEntry, JournalEntry.new))
          .where((j) => within(dayString(j.date)))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date)),
      visits: (await all(EntityType.visit, Visit.new))
          .where((v) => within(dayString(v.date)))
          .toList(),
      // Drafts are not public yet.
      meetings: (await all(EntityType.meeting, Meeting.new))
          .where((m) =>
              m.status == MeetingStatus.diffuse && within(dayString(m.date)))
          .toList(),
      photos: photos,
      fonts: [
        for (final name in ['Archivo-400', 'Archivo-600', 'ArchivoLarge-700'])
          await File(p.join(assets.path, 'fonts', '$name.ttf')).readAsBytes(),
      ],
    );
    return _draw(material);
  }

  // Static, so that the isolate receives only the material.
  static Future<Uint8List> _draw(_Material material) =>
      Isolate.run(() => _Report(material).save());
}

const _ink = PdfColor.fromInt(0xFF14191E);
const _soft = PdfColor.fromInt(0xFF515C66);
const _line = PdfColor.fromInt(0xFFD3D8DC);
const _accent = PdfColor.fromInt(0xFF1746A2);

class _Report {
  _Report(this.m);
  final _Material m;

  late final _title = pw.TextStyle(
      font: pw.Font.ttf(m.fonts[2].buffer.asByteData()), color: _ink);

  static String _date(DateTime d) =>
      '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';
  static String _day(String day) => _date(DateTime.parse(day));

  Future<Uint8List> save() {
    final document = pw.Document(
      title: 'Rapport de chantier, ${m.project.name}',
      author: m.author,
      creator: 'Cordeau',
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(m.fonts[0].buffer.asByteData()),
        bold: pw.Font.ttf(m.fonts[1].buffer.asByteData()),
      ).copyWith(
          defaultTextStyle:
              const pw.TextStyle(fontSize: 9.5, color: _ink, lineSpacing: 2)),
    );
    document.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(42, 40, 42, 36),
      maxPages: 200,
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _small('${m.project.name}, rapport du ${_date(m.today)}'),
          _small('${context.pageNumber} / ${context.pagesCount}'),
        ],
      ),
      build: (_) => [
        ..._head(),
        ..._progress(),
        ..._tasks(),
        ..._schedule(),
        ..._observations(),
        ..._journal(),
        ..._visits(),
        ..._meetings(),
        ..._photos(),
      ],
    ));
    return document.save();
  }

  pw.Widget _small(String text) =>
      pw.Text(text, style: const pw.TextStyle(fontSize: 8, color: _soft));

  /// A heading never stays alone at the foot of a page.
  List<pw.Widget> _section(String text) => [
        pw.NewPage(freeSpace: 130),
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 20, bottom: 8),
          child: pw.Text(text, style: _title.copyWith(fontSize: 14)),
        ),
      ];

  List<pw.Widget> _head() => [
        pw.Text('Rapport de chantier',
            style: const pw.TextStyle(fontSize: 11, color: _accent)),
        pw.SizedBox(height: 4),
        pw.Text(m.project.name, style: _title.copyWith(fontSize: 25)),
        pw.SizedBox(height: 6),
        pw.Text([
          if (m.project.reference.isNotEmpty) m.project.reference,
          if (m.project.address.isNotEmpty) m.project.address,
        ].join(' · ')),
        pw.Text(
            'Période du ${_day(m.from)} au ${_day(m.to)}, établi par ${m.author}.'),
        pw.SizedBox(height: 14),
        _table([
          'Intervenant',
          'Rôle',
          'Entreprise',
          "Corps d'état"
        ], [
          for (final member in m.members)
            [member.name, member.role.label, member.company, member.lot],
        ]),
      ];

  /// The string line: a thin cord, thick up to the progress.
  pw.Widget _cord(double share, {double height = 14}) => pw.CustomPaint(
        size: PdfPoint(double.infinity, height),
        painter: (canvas, size) {
          final y = size.y / 2;
          const pin = 3.5;
          final right = size.x - pin;
          canvas
            ..setStrokeColor(_line)
            ..setLineWidth(1.6)
            ..drawLine(pin, y, right, y)
            ..strokePath()
            ..setStrokeColor(_accent)
            ..setLineWidth(4)
            ..drawLine(pin, y, pin + (right - pin) * share, y)
            ..strokePath()
            ..setFillColor(share > 0 ? _accent : _line)
            ..drawEllipse(pin, y, pin, pin)
            ..fillPath()
            ..setFillColor(share >= 1 ? _accent : _line)
            ..drawEllipse(right, y, pin, pin)
            ..fillPath();
        },
      );

  String _percent(double share) => '${(share * 100).round()} %';

  List<pw.Widget> _progress() {
    final overall = overallProgress(m.tasks);
    return [
      ..._section('Avancement'),
      pw.Text(_percent(overall), style: _title.copyWith(fontSize: 30)),
      _cord(overall),
      pw.SizedBox(height: 8),
      for (final MapEntry(key: lot, value: share)
          in progressByLot(m.tasks).entries)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(children: [
            pw.SizedBox(
                width: 130,
                child: pw.Text(lot.isEmpty ? "Sans corps d'état" : lot)),
            pw.Expanded(child: _cord(share, height: 10)),
            pw.SizedBox(
                width: 44,
                child: pw.Text(_percent(share), textAlign: pw.TextAlign.right)),
          ]),
        ),
      pw.SizedBox(height: 4),
      _small(
          'Moyenne des tâches. Une tâche compte pour 100 % une fois validée, '
          'pour 95 % au plus avant cela.'),
    ];
  }

  List<pw.Widget> _tasks() {
    final open = m.tasks.where((t) => t.status != TaskStatus.terminee).toList()
      ..sort((a, b) =>
          (a.dueDate ?? DateTime(9999)).compareTo(b.dueDate ?? DateTime(9999)));
    return [
      ..._section('Tâches ouvertes'),
      if (open.isEmpty)
        pw.Text('Aucune tâche ouverte.')
      else
        _table([
          'Tâche',
          'Confiée à',
          'Priorité',
          'Échéance',
          'Statut'
        ], [
          for (final task in open)
            [
              [
                task.title,
                if (task.blockedReason.isNotEmpty)
                  'Blocage : ${task.blockedReason}',
              ].join('\n'),
              m.name(task.assigneeId),
              task.priority.label,
              task.dueDate == null
                  ? ''
                  : '${_date(task.dueDate!)}${task.isLate(m.today) ? '\nen retard' : ''}',
              '${task.status.label}\n${task.progress} %',
            ],
        ], widths: const [
          3.4,
          1.7,
          1,
          1.2,
          1.1
        ]),
    ];
  }

  List<pw.Widget> _schedule() => m.interventions.isEmpty
      ? []
      : [
          ..._section('Interventions'),
          _table([
            'Intervention',
            'Intervenant',
            'Du',
            'Au',
            'Statut'
          ], [
            for (final item in m.interventions)
              [
                item.title,
                m.name(item.assigneeId),
                _date(item.startDate),
                _date(item.endDate),
                item.status.label,
              ],
          ], widths: const [
            3,
            1.7,
            1.1,
            1.1,
            1.1
          ]),
        ];

  List<pw.Widget> _observations() => m.observations.isEmpty
      ? []
      : [
          ..._section('Observations et actions correctives'),
          _table([
            'Observation',
            'Gravité',
            'À traiter par',
            'Avant le',
            'Statut'
          ], [
            for (final item in m.observations)
              [
                [
                  item.title,
                  for (final action
                      in m.actions.where((a) => a.observationId == item.id))
                    '- ${action.description} (${action.status.label.toLowerCase()})',
                ].join('\n'),
                item.severity.label,
                m.name(item.assigneeId),
                item.dueDate == null ? '' : _date(item.dueDate!),
                item.status.label,
              ],
          ], widths: const [
            3.4,
            1,
            1.6,
            1.1,
            1.2
          ]),
        ];

  List<pw.Widget> _journal() => m.journal.isEmpty
      ? []
      : [
          ..._section('Journal de chantier'),
          for (final entry in m.journal) ...[
            pw.Text('${_date(entry.date)}, ${m.name(entry.createdBy)}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            _small([
              entry.weather.label,
              if (entry.temperature != null) '${entry.temperature} °C',
              'effectif ${entry.workforce}',
            ].join(', ')),
            ..._paragraphs(entry.workDone),
            if (entry.deliveries.isNotEmpty)
              ..._paragraphs('Livraisons : ${entry.deliveries}'),
            if (entry.incidents.isNotEmpty)
              ..._paragraphs('Incidents : ${entry.incidents}'),
            pw.SizedBox(height: 9),
          ],
        ];

  List<pw.Widget> _visits() => m.visits.isEmpty
      ? []
      : [
          ..._section('Visites'),
          for (final visit in m.visits) ...[
            pw.Text(
                '${_date(visit.date)}, ${visit.purpose} (${visit.status.label.toLowerCase()})',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            if (visit.attendees.isNotEmpty)
              ..._paragraphs('Présents : ${visit.attendees}'),
            ..._paragraphs(visit.findings),
            pw.SizedBox(height: 9),
          ],
        ];

  List<pw.Widget> _meetings() => m.meetings.isEmpty
      ? []
      : [
          ..._section('Réunions'),
          for (final meeting in m.meetings) ...[
            pw.Text('${_date(meeting.date)}, ${meeting.subject}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            if (meeting.attendees.isNotEmpty)
              ..._paragraphs('Présents : ${meeting.attendees}'),
            ..._paragraphs(meeting.minutes),
            if (meeting.decisions.isNotEmpty)
              ..._paragraphs('Décisions : ${meeting.decisions}'),
            pw.SizedBox(height: 9),
          ],
        ];

  List<pw.Widget> _photos() => m.photos.isEmpty
      ? []
      : [
          ..._section('Photos'),
          pw.Wrap(spacing: 12, runSpacing: 14, children: [
            for (final (photo, bytes) in m.photos)
              pw.SizedBox(
                width: 249,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Image(pw.MemoryImage(bytes),
                        width: 249, height: 166, fit: pw.BoxFit.cover),
                    pw.SizedBox(height: 4),
                    if (photo.caption.isNotEmpty)
                      pw.Text(photo.caption, maxLines: 3),
                    _small(
                        '${_date(photo.takenAt)}, ${m.name(photo.createdBy)}'),
                  ],
                ),
              ),
          ]),
        ];

  /// One widget per line, so that a long text can cross a page break.
  List<pw.Widget> _paragraphs(String text) => [
        for (final line in text.split('\n'))
          if (line.trim().isNotEmpty)
            pw.Paragraph(
                text: line.trim(),
                margin: const pw.EdgeInsets.only(top: 3),
                textAlign: pw.TextAlign.left,
                style: const pw.TextStyle(
                    fontSize: 9.5, color: _ink, lineSpacing: 2)),
      ];

  pw.Widget _table(List<String> head, List<List<String>> rows,
          {List<double>? widths}) =>
      pw.TableHelper.fromTextArray(
        headers: head,
        data: rows,
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: _line, width: .6),
          bottom: pw.BorderSide(color: _line, width: .6),
        ),
        headerDecoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _ink, width: 1.2))),
        headerStyle:
            pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerAlignment: pw.Alignment.centerLeft,
        cellAlignment: pw.Alignment.topLeft,
        cellPadding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        columnWidths: widths == null
            ? null
            : {
                for (final (index, width) in widths.indexed)
                  index: pw.FlexColumnWidth(width),
              },
      );
}
