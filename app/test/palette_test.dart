import 'dart:math' as math;

import 'package:cordeau/core/theme/palette.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Distance between two colours as the eye sees it (CIE76 in Lab).
double _distance(Color a, Color b) {
  List<double> lab(Color c) {
    double linear(double v) =>
        v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    final r = linear(c.r), g = linear(c.g), b = linear(c.b);
    double f(double t) =>
        t > .008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final x = f((.4124 * r + .3576 * g + .1805 * b) / .9505);
    final y = f(.2126 * r + .7152 * g + .0722 * b);
    final z = f((.0193 * r + .1192 * g + .9505 * b) / 1.089);
    return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
  }

  final p = lab(a), q = lab(b);
  return math.sqrt([
    for (var i = 0; i < 3; i++) math.pow(p[i] - q[i], 2).toDouble(),
  ].reduce((a, b) => a + b));
}

/// Every colour the wheel can give, roughly.
Iterable<Palette> _palettes() sync* {
  for (final dark in [false, true]) {
    for (var hue = 0; hue < 360; hue += 15) {
      for (final saturation in [0.0, .35, .7, 1.0]) {
        for (final value in [0.0, .25, .5, .75, 1.0]) {
          yield Palette.from(
              HSVColor.fromAHSV(1, hue.toDouble(), saturation, value).toColor(),
              dark: dark);
        }
      }
    }
  }
}

void main() {
  test('texts and controls stay readable with every colour', () {
    for (final p in _palettes()) {
      final why = '${p.accent} dark=${p.dark}';
      expect(contrast(p.onAccent, p.accent), greaterThanOrEqualTo(4.5),
          reason: 'text on the colour, $why');
      for (final ground in [p.canvas, p.surface, p.accentWash]) {
        expect(contrast(p.accentInk, ground), greaterThanOrEqualTo(4.5),
            reason: 'coloured text, $why');
      }
      for (final ground in [p.canvas, p.surface, p.raised]) {
        expect(contrast(p.ink, ground), greaterThanOrEqualTo(7), reason: why);
        expect(contrast(p.inkSoft, ground), greaterThanOrEqualTo(4.5),
            reason: why);
      }
    }
  });

  test('statuses and priorities stay readable with every colour', () {
    for (final p in _palettes()) {
      final tones = [
        ...TaskStatus.values.map(p.task),
        ...Priority.values.map(p.priority),
        ...Severity.values.map(p.severity),
        ...Visa.values.map(p.visa),
      ];
      for (final tone in tones) {
        for (final ground in [tone.wash, p.surface, p.canvas]) {
          expect(contrast(tone.ink, ground), greaterThanOrEqualTo(4.5),
              reason: '${tone.ink} on $ground, ${p.accent} dark=${p.dark}');
        }
      }
    }
  });

  test('statuses do not follow the theme and differ from each other', () {
    for (final dark in [false, true]) {
      final a = Palette.from(const Color(0xFFFF0000), dark: dark);
      final b = Palette.from(const Color(0xFF00AA88), dark: dark);
      for (final status in TaskStatus.values) {
        expect(a.task(status).ink, b.task(status).ink);
        for (final other in TaskStatus.values) {
          if (other == status) continue;
          expect(
              _distance(a.task(status).ink, a.task(other).ink), greaterThan(20),
              reason: '$status and $other, dark=$dark');
        }
      }
    }
  });
}
