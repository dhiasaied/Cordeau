import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/file_cache.dart';
import '../../data/providers.dart';
import '../documents/document_page.dart';

/// Chooses a period and receives the site report as a PDF.
class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key, required this.site});
  final Project site;
  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  late DateTime _to = today(ref);
  late DateTime _from = _before(30);
  int? _preset = 30;
  File? _file;

  DateTime _before(int days) {
    final now = today(ref);
    return DateTime(now.year, now.month, now.day - days);
  }

  void _choose(DateTime from, DateTime to, int? preset) => setState(() {
        _from = from;
        _to = to;
        _preset = preset;
        _file = null;
      });

  Future<void> _pick() async {
    final now = today(ref);
    final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: now,
        initialDateRange: DateTimeRange(start: _from, end: _to));
    if (range != null) _choose(range.start, range.end, null);
  }

  Future<void> _generate() async {
    final folder = handoverFolder;
    final file = File(p.join(folder.path,
        'rapport-${dayString(_from)}-${dayString(_to)}-${widget.site.id.substring(0, 8)}.pdf'));
    if (await file.exists()) await file.delete();
    await ref.read(apiProvider).download(
        '/v1/projects/${widget.site.id}/report.pdf',
        file,
        {'from': dayString(_from), 'to': dayString(_to)});
    if (mounted) setState(() => _file = file);
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Rapport PDF')),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        Text(widget.site.name, style: Type.title),
        const SizedBox(height: 8),
        Text(
            'Avancement, tâches ouvertes, interventions, observations, journal, visites, réunions et photos de la période.',
            style: Type.body.copyWith(color: palette.inkSoft)),
        const SectionTitle('Période'),
        ChoiceBar<int?>(
          values: const [7, 30, 90, null],
          label: (days) => days == null ? 'Autres dates' : '$days jours',
          selected: _preset,
          onSelected: (days) =>
              days == null ? _pick() : _choose(_before(days), today(ref), days),
        ),
        const SizedBox(height: 14),
        Text('Du ${fullDay(_from)} au ${fullDay(_to)}', style: Type.strong),
        const SizedBox(height: 22),
        if (_file == null)
          ActionButton(
              label: 'Générer le rapport',
              icon: PhosphorIconsBold.filePdf,
              onPressed: _generate)
        else ...[
          Row(children: [
            Icon(PhosphorIconsFill.checkCircle, color: palette.green.ink),
            const SizedBox(width: 10),
            const Expanded(
                child: Text('Le rapport est prêt.', style: Type.strong)),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
                label: 'Ouvrir',
                icon: PhosphorIconsBold.arrowSquareOut,
                onPressed: () => openOutside(
                    _file!, 'Rapport ${widget.site.name}', FileKind.pdf)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
                label: 'Partager',
                icon: PhosphorIconsBold.shareNetwork,
                quiet: true,
                onPressed: () async {
                  await Share.shareXFiles(
                      [XFile(_file!.path, mimeType: 'application/pdf')],
                      subject: 'Rapport de chantier, ${widget.site.name}');
                }),
          ),
        ],
      ]),
    );
  }
}
