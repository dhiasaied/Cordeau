import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';

/// Picks any colour: turn the ring for the hue, move inside the square for
/// its strength and lightness. Every screen follows the finger.
class ChalkWheel extends StatefulWidget {
  const ChalkWheel(
      {super.key,
      required this.color,
      required this.onChanged,
      required this.onDone});
  final Color color;
  final ValueChanged<Color> onChanged;
  final VoidCallback onDone;

  @override
  State<ChalkWheel> createState() => _ChalkWheelState();
}

enum _Zone { ring, square }

class _ChalkWheelState extends State<ChalkWheel> {
  static const _ring = 34.0;
  late HSVColor _value = HSVColor.fromColor(widget.color);
  _Zone? _zone;

  @override
  void didUpdateWidget(ChalkWheel old) {
    super.didUpdateWidget(old);
    // Grey and black lose their hue: keep ours while they come from here.
    if (widget.color.argb != _value.toColor().argb) {
      _value = HSVColor.fromColor(widget.color);
    }
  }

  void _emit(HSVColor next) {
    setState(() => _value = next);
    widget.onChanged(next.toColor());
  }

  static double _squareSide(double size) =>
      (size / 2 - _ring - 12) * math.sqrt2;

  void _start(Offset at, double size) {
    final fromCentre = at - Offset(size / 2, size / 2);
    _zone =
        fromCentre.distance > size / 2 - _ring - 8 ? _Zone.ring : _Zone.square;
    _follow(at, size);
  }

  void _follow(Offset at, double size) {
    final fromCentre = at - Offset(size / 2, size / 2);
    if (_zone == _Zone.ring) {
      final turn = math.atan2(fromCentre.dy, fromCentre.dx) * 180 / math.pi;
      final hue = (turn + 90) % 360;
      if ((hue ~/ 15) != (_value.hue ~/ 15)) HapticFeedback.selectionClick();
      _emit(_value.withHue(hue));
    } else {
      final side = _squareSide(size);
      _emit(_value
          .withSaturation((fromCentre.dx / side + .5).clamp(0, 1))
          .withValue((.5 - fromCentre.dy / side).clamp(0, 1)));
    }
  }

  void _step(double degrees) {
    _emit(_value.withHue((_value.hue + degrees) % 360));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final size = math.min(box.maxWidth, 310.0);
        return Center(
          child: Semantics(
            label: 'Teinte du thème',
            value: '${_value.hue.round()} degrés',
            increasedValue: '${((_value.hue + 10) % 360).round()} degrés',
            decreasedValue: '${((_value.hue - 10) % 360).round()} degrés',
            onIncrease: () => _step(10),
            onDecrease: () => _step(-10),
            child: GestureDetector(
              onPanDown: (d) => _start(d.localPosition, size),
              onPanUpdate: (d) => _follow(d.localPosition, size),
              onPanEnd: (_) => widget.onDone(),
              onPanCancel: widget.onDone,
              child: CustomPaint(
                size: Size.square(size),
                painter: _WheelPainter(
                    _value, _squareSide(size), _ring, Palette.of(context)),
              ),
            ),
          ),
        );
      });
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.value, this.side, this.ring, this.palette);
  final HSVColor value;
  final double side;
  final double ring;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2 - ring / 2;

    // 48 separate strokes, like sticks of chalk set in a circle.
    const sticks = 48;
    for (var i = 0; i < sticks; i++) {
      final angle = i * 2 * math.pi / sticks - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final hue = i * 360 / sticks;
      final gap = ((value.hue - hue + 540) % 360 - 180).abs();
      final reach = gap < 22 ? (1 - gap / 22) * 5 : 0.0;
      canvas.drawLine(
        centre + direction * (radius - ring / 2 + 8 - reach),
        centre + direction * (radius + ring / 2 - 7 + reach),
        Paint()
          ..color = HSVColor.fromAHSV(1, hue, .82, .88).toColor()
          ..strokeWidth = size.width * .042
          ..strokeCap = StrokeCap.round,
      );
    }

    final square = Rect.fromCenter(center: centre, width: side, height: side);
    final shape = RRect.fromRectAndRadius(square, const Radius.circular(18));
    final pure = HSVColor.fromAHSV(1, value.hue, 1, 1).toColor();
    canvas
      ..drawRRect(
          shape,
          Paint()
            ..shader = LinearGradient(colors: [Colors.white, pure])
                .createShader(square))
      ..drawRRect(
          shape,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
            ).createShader(square));

    void handle(Offset at, Color fill, double r) => canvas
      ..drawCircle(at, r + 4, Paint()..color = const Color(0xFF14191E))
      ..drawCircle(at, r + 2, Paint()..color = Colors.white)
      ..drawCircle(at, r - 1, Paint()..color = fill);

    final turn = (value.hue - 90) * math.pi / 180;
    handle(centre + Offset(math.cos(turn), math.sin(turn)) * radius,
        HSVColor.fromAHSV(1, value.hue, .82, .88).toColor(), 13);
    handle(
        square.topLeft +
            Offset(value.saturation * side, (1 - value.value) * side),
        value.toColor(),
        12);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.value != value || old.side != side || old.palette != palette;
}

/// Ready-made pigments, named.
class PigmentButton extends StatelessWidget {
  const PigmentButton(
      {super.key,
      required this.name,
      required this.color,
      required this.selected,
      required this.onTap});
  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(selected ? 22 : 12),
                border: Border.all(
                    color: selected ? palette.ink : palette.line, width: 2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(name, style: Type.strong.copyWith(fontSize: 15))),
          ]),
        ),
      ),
    );
  }
}
