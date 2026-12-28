import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// The mason's string line, Cordeau's signature: a cord stretched between two
/// pins, tinted up to [progress]. It vibrates like a plucked string when it
/// appears and each time the progress changes.
class Cord extends StatefulWidget {
  const Cord({
    super.key,
    required this.progress,
    this.color,
    this.track,
    this.height = 28,
    this.thickness = 5,
    this.semanticLabel,
  });

  final double progress;
  final Color? color;
  final Color? track;
  final double height;
  final double thickness;
  final String? semanticLabel;

  @override
  State<Cord> createState() => _CordState();
}

class _CordState extends State<Cord> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));
  double _from = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _pluck();
    }
  }

  void _pluck() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(Cord old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      _from = old.progress;
      _pluck();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Semantics(
      label: widget.semanticLabel ??
          'Avancement ${(widget.progress * 100).round()} %',
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return CustomPaint(
              size: Size(double.infinity, widget.height),
              painter: CordPainter(
                progress: _from +
                    (widget.progress - _from) *
                        Curves.easeOutCubic.transform(t),
                swing: math.cos(t * 34) * math.exp(-t * 5) * (1 - t),
                color: widget.color ?? palette.accentInk,
                track: widget.track ?? palette.line,
                thickness: widget.thickness,
              ),
            );
          },
        ),
      ),
    );
  }
}

class CordPainter extends CustomPainter {
  const CordPainter({
    required this.progress,
    required this.swing,
    required this.color,
    required this.track,
    required this.thickness,
  });

  final double progress;

  /// Displacement of the middle, from -1 to 1.
  final double swing;
  final Color color;
  final Color track;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final pin = thickness * .95;
    final left = pin;
    final right = size.width - pin;
    final length = right - left;
    if (length <= 0) return;
    final reach = (middle - thickness) * swing;
    Offset at(double share) => Offset(
        left + length * share, middle + math.sin(share * math.pi) * reach);
    Path between(double from, double to) {
      final path = Path()..moveTo(at(from).dx, at(from).dy);
      final steps = math.max(2, ((to - from) * 36).ceil());
      for (var i = 1; i <= steps; i++) {
        final point = at(from + (to - from) * i / steps);
        path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    final done = progress.clamp(0.0, 1.0);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        between(0, 1),
        stroke
          ..color = track
          ..strokeWidth = thickness * .4);
    if (done > 0) {
      canvas.drawPath(
          between(0, done),
          stroke
            ..color = color
            ..strokeWidth = thickness);
    }
    canvas
      ..drawCircle(at(0), pin, Paint()..color = done > 0 ? color : track)
      ..drawCircle(at(1), pin, Paint()..color = done >= 1 ? color : track);
  }

  @override
  bool shouldRepaint(CordPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.swing != swing ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

/// A cord that keeps vibrating while something is under way.
class CordLoader extends StatefulWidget {
  const CordLoader({super.key, this.color, this.width = 96});
  final Color? color;
  final double width;

  @override
  State<CordLoader> createState() => _CordLoaderState();
}

class _CordLoaderState extends State<CordLoader>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Palette.of(context).accentInk;
    return Semantics(
      label: 'Chargement',
      child: SizedBox(
        width: widget.width,
        height: 30,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: CordPainter(
              progress: 1,
              swing: math.sin(_controller.value * math.pi * 2) * .7,
              color: color,
              track: color,
              thickness: 4,
            ),
          ),
        ),
      ),
    );
  }
}
