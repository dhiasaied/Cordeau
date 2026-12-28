import 'dart:math' as math;

import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';

/// WCAG contrast between two opaque colours, from 1 to 21.
double contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return math.max(x, y) / math.min(x, y);
}

extension ColorValue on Color {
  /// The colour as one number, to store and compare it.
  int get argb {
    int byte(double channel) => (channel * 255).round() & 0xFF;
    return byte(a) << 24 | byte(r) << 16 | byte(g) << 8 | byte(b);
  }
}

Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// [color], moved away from [background] just enough to be read on it.
Color readableOn(Color color, Color background, {double ratio = 4.5}) {
  final goal =
      background.computeLuminance() > .18 ? Colors.black : Colors.white;
  var result = color;
  for (var t = 0.0; contrast(result, background) < ratio && t < 1; t += .04) {
    result = mix(color, goal, t + .04);
  }
  return result;
}

/// A meaning with its colour. Statuses and priorities do not follow the
/// chosen theme, so that red always means blocked, on every phone.
class Tone {
  const Tone(this.ink, this.wash);

  /// Text and icons.
  final Color ink;

  /// The surface behind them.
  final Color wash;
}

/// All colours of the interface. Everything except [Tone]s derives from one
/// colour picked by the person.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette._({
    required this.dark,
    required this.accent,
    required this.onAccent,
    required this.accentInk,
    required this.accentWash,
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.ink,
    required this.inkSoft,
    required this.line,
  });

  factory Palette.from(Color seed, {required bool dark}) {
    final accent = seed.withValues(alpha: 1);
    final canvas = dark
        ? mix(const Color(0xFF0F1215), accent, .03)
        : mix(const Color(0xFFEDEFF1), accent, .025);
    final surface = dark
        ? mix(const Color(0xFF191D22), accent, .04)
        : const Color(0xFFFFFFFF);
    final wash = mix(surface, accent, dark ? .22 : .1);
    // Read on the canvas, on cards and on its own wash alike.
    var accentInk = readableOn(accent, canvas);
    accentInk = readableOn(accentInk, wash);
    return Palette._(
      dark: dark,
      accent: accent,
      onAccent:
          contrast(Colors.white, accent) >= 4.5 ? Colors.white : Colors.black,
      accentInk: readableOn(accentInk, surface),
      accentWash: wash,
      canvas: canvas,
      surface: surface,
      raised: dark ? const Color(0xFF262C33) : const Color(0xFFF4F5F6),
      ink: dark ? const Color(0xFFF0F3F5) : const Color(0xFF14191E),
      inkSoft: dark ? const Color(0xFFA7B1BB) : const Color(0xFF515C66),
      line: dark ? const Color(0xFF323A42) : const Color(0xFFD3D8DC),
    );
  }

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  final bool dark;
  final Color accent;
  final Color onAccent;
  final Color accentInk;
  final Color accentWash;
  final Color canvas;
  final Color surface;
  final Color raised;
  final Color ink;
  final Color inkSoft;
  final Color line;

  Tone _tone(int light, int darkInk) {
    final ink = Color(dark ? darkInk : light);
    return Tone(ink, mix(surface, ink, dark ? .16 : .1));
  }

  Tone get neutral => _tone(0xFF4A5560, 0xFFB4BEC8);
  Tone get blue => _tone(0xFF1557B0, 0xFF82B4FF);
  Tone get red => _tone(0xFFB3202C, 0xFFFF9A9A);
  Tone get violet => _tone(0xFF6C35A8, 0xFFCBA6FF);
  Tone get green => _tone(0xFF176B3A, 0xFF74D69B);
  Tone get orange => _tone(0xFF974300, 0xFFFFB169);

  Tone task(TaskStatus status) => switch (status) {
        TaskStatus.aFaire => neutral,
        TaskStatus.enCours => blue,
        TaskStatus.bloquee => red,
        TaskStatus.aValider => violet,
        TaskStatus.terminee => green,
      };

  Tone priority(Priority priority) => switch (priority) {
        Priority.basse || Priority.normale => neutral,
        Priority.haute => orange,
        Priority.critique => red,
      };

  Tone intervention(InterventionStatus status) => switch (status) {
        InterventionStatus.planifiee => neutral,
        InterventionStatus.confirmee => violet,
        InterventionStatus.enCours => blue,
        InterventionStatus.terminee => green,
        InterventionStatus.annulee => red,
      };

  Tone observation(ObservationStatus status) => switch (status) {
        ObservationStatus.ouverte => red,
        ObservationStatus.enTraitement => blue,
        ObservationStatus.aVerifier => violet,
        ObservationStatus.cloturee => green,
      };

  Tone severity(Severity severity) => switch (severity) {
        Severity.mineure => neutral,
        Severity.majeure => orange,
        Severity.critique => red,
      };

  Tone action(ActionStatus status) => switch (status) {
        ActionStatus.aRealiser => neutral,
        ActionStatus.realisee => violet,
        ActionStatus.validee => green,
        ActionStatus.refusee => red,
      };

  Tone visa(Visa visa) => switch (visa) {
        Visa.enAttente => neutral,
        Visa.approuve => green,
        Visa.approuveReserves => orange,
        Visa.refuse => red,
      };

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color at(Color Function(Palette p) of) => mix(of(this), of(other), t);
    return Palette._(
      dark: t < .5 ? dark : other.dark,
      accent: at((p) => p.accent),
      onAccent: t < .5 ? onAccent : other.onAccent,
      accentInk: at((p) => p.accentInk),
      accentWash: at((p) => p.accentWash),
      canvas: at((p) => p.canvas),
      surface: at((p) => p.surface),
      raised: at((p) => p.raised),
      ink: at((p) => p.ink),
      inkSoft: at((p) => p.inkSoft),
      line: at((p) => p.line),
    );
  }
}
