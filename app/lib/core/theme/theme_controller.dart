import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'palette.dart';

/// Pigments of real chalk lines and site markings, as starting points.
const pigments = <String, Color>{
  'Bleu de traçage': Color(0xFF1746A2),
  'Ocre rouge': Color(0xFFA63A24),
  'Vert de repérage': Color(0xFF0F6B53),
  'Orange signal': Color(0xFFF26A1B),
  'Jaune balise': Color(0xFFF2B705),
  'Prune': Color(0xFF6A2C5B),
  'Graphite': Color(0xFF2B3138),
};

@immutable
class ThemeChoice {
  const ThemeChoice(this.color, this.mode);
  final Color color;
  final ThemeMode mode;
}

final themeProvider =
    NotifierProvider<ThemeController, ThemeChoice>(ThemeController.new);

class ThemeController extends Notifier<ThemeChoice> {
  @override
  ThemeChoice build() {
    final saved = ref.watch(preferencesProvider).read();
    final color = saved['color'];
    return ThemeChoice(
      color is int ? Color(color) : pigments.values.first,
      ThemeMode.values.where((m) => m.name == saved['mode']).firstOrNull ??
          ThemeMode.system,
    );
  }

  /// Follows the finger; [save] once it is lifted.
  void preview(Color color) => state = ThemeChoice(color, state.mode);

  void pick(Color color) {
    preview(color);
    save();
  }

  void setMode(ThemeMode mode) {
    state = ThemeChoice(state.color, mode);
    save();
  }

  void save() => ref.read(preferencesProvider).write({
        'color': state.color.argb,
        'mode': state.mode.name,
      });
}
