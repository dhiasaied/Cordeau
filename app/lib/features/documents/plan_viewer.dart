import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';
import '../observations/observation_form.dart';

/// Observations pinned on a plan, in creation order.
List<Observation> pinnedOn(WidgetRef ref, SiteDocument document) => [
      for (final o in watchRecords(ref, EntityType.observation,
              document.projectId, Observation.new) ??
          const <Held<Observation>>[])
        if (o.value.documentId == document.id && o.value.pinX != null) o.value,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

class PlanPreview extends ConsumerWidget {
  const PlanPreview({super.key, required this.document, required this.file});
  final SiteDocument document;
  final File file;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final count = pinnedOn(ref, document).length;
    return Sheet(
      padding: EdgeInsets.zero,
      onTap: () => open(context, PlanViewer(document: document, file: file)),
      child: Column(children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: ColoredBox(
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              child: Hero(
                tag: 'plan${document.id}',
                child: Image.file(file,
                    fit: BoxFit.contain,
                    semanticLabel: document.title,
                    cacheWidth: 1400),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(PhosphorIconsRegular.mapPin, color: palette.accentInk),
            const SizedBox(width: 10),
            Expanded(
                child: Text(
                    count == 0
                        ? 'Ouvrir le plan et y placer une observation'
                        : 'Ouvrir le plan : $count ${count == 1 ? 'repère' : 'repères'}',
                    style: Type.strong.copyWith(fontSize: 15))),
            const Icon(PhosphorIconsRegular.arrowsOut, size: 20),
          ]),
        ),
      ]),
    );
  }
}

/// The plan at full size. A long press drops a pin and starts an observation
/// at that exact place.
class PlanViewer extends ConsumerStatefulWidget {
  const PlanViewer({super.key, required this.document, required this.file});
  final SiteDocument document;
  final File file;
  @override
  ConsumerState<PlanViewer> createState() => _PlanViewerState();
}

class _PlanViewerState extends ConsumerState<PlanViewer> {
  final _zoom = TransformationController();
  Size? _picture;
  late final ImageStream _stream =
      FileImage(widget.file).resolve(ImageConfiguration.empty);
  late final _listener = ImageStreamListener((info, _) {
    final size =
        Size(info.image.width.toDouble(), info.image.height.toDouble());
    info.dispose();
    if (mounted) setState(() => _picture = size);
  });

  @override
  void initState() {
    super.initState();
    _stream.addListener(_listener);
  }

  @override
  void dispose() {
    _stream.removeListener(_listener);
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _drop(Offset at, Size size) async {
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    await open(
        context,
        ObservationForm(
          projectId: widget.document.projectId,
          document: widget.document,
          pin: Offset((at.dx / size.width).clamp(0, 1),
              (at.dy / size.height).clamp(0, 1)),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final pins = pinnedOn(ref, widget.document);
    final canPin = ref
            .watch(accessProvider(widget.document.projectId))
            ?.can(Permission.observationCreate) ??
        false;
    return Scaffold(
      appBar: AppBar(title: Text(widget.document.title)),
      body: Column(children: [
        Expanded(
          child: ColoredBox(
            color: palette.raised,
            child: _picture == null
                ? const Loading()
                : LayoutBuilder(builder: (context, box) {
                    final fitted =
                        applyBoxFit(BoxFit.contain, _picture!, box.biggest)
                            .destination;
                    return InteractiveViewer(
                      transformationController: _zoom,
                      maxScale: 8,
                      child: Center(
                        child: SizedBox.fromSize(
                          size: fitted,
                          child: Stack(clipBehavior: Clip.none, children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onLongPressStart: canPin
                                    ? (d) => _drop(d.localPosition, fitted)
                                    : null,
                                child: Hero(
                                  tag: 'plan${widget.document.id}',
                                  child: ColoredBox(
                                    color: Colors.white,
                                    child: Image.file(widget.file,
                                        fit: BoxFit.fill,
                                        semanticLabel: widget.document.title),
                                  ),
                                ),
                              ),
                            ),
                            for (final (index, pin) in pins.indexed)
                              Positioned(
                                left: pin.pinX! * fitted.width - 24,
                                top: pin.pinY! * fitted.height - 24,
                                child: _Pin(
                                    number: index + 1,
                                    observation: pin,
                                    zoom: _zoom),
                              ),
                          ]),
                        ),
                      ),
                    );
                  }),
          ),
        ),
        if (canPin)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                  'Appuyez longuement sur le plan pour y placer une observation.',
                  textAlign: TextAlign.center,
                  style: Type.small.copyWith(color: palette.inkSoft)),
            ),
          ),
      ]),
    );
  }
}

/// Keeps its size on screen whatever the zoom.
class _Pin extends StatelessWidget {
  const _Pin(
      {required this.number, required this.observation, required this.zoom});
  final int number;
  final Observation observation;
  final TransformationController zoom;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return ValueListenableBuilder(
      valueListenable: zoom,
      builder: (context, matrix, child) =>
          Transform.scale(scale: 1 / matrix.getMaxScaleOnAxis(), child: child),
      child: Semantics(
        button: true,
        label: 'Observation $number : ${observation.title}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push(
              '/chantier/${observation.projectId}/observation/${observation.id}'),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.observation(observation.status).ink,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 2.5),
                ),
                child: Text('$number',
                    textScaler: TextScaler.noScaling,
                    style: Type.label.copyWith(color: palette.surface)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
