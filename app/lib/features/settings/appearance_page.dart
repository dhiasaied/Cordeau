import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import 'chalk_wheel.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(themeProvider);
    final controller = ref.read(themeProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Apparence')),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        ChalkWheel(
            color: choice.color,
            onChanged: controller.preview,
            onDone: controller.save),
        const SizedBox(height: 10),
        Text(
            '#${(choice.color.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
            textAlign: TextAlign.center,
            style: Type.section),
        const SectionTitle('Pigments'),
        LayoutBuilder(
          builder: (context, box) => Wrap(children: [
            for (final MapEntry(key: name, value: color) in pigments.entries)
              SizedBox(
                width: box.maxWidth / 2,
                child: PigmentButton(
                  name: name,
                  color: color,
                  selected: color.argb == choice.color.argb,
                  onTap: () => controller.pick(color),
                ),
              ),
          ]),
        ),
        const SectionTitle('Luminosité'),
        ChoiceBar<ThemeMode>(
          values: ThemeMode.values,
          label: (mode) => switch (mode) {
            ThemeMode.system => "Comme l'appareil",
            ThemeMode.light => 'Clair',
            ThemeMode.dark => 'Sombre',
          },
          selected: choice.mode,
          onSelected: controller.setMode,
        ),
        const SectionTitle('Aperçu'),
        Sheet(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Cord(progress: .62),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final status in TaskStatus.values) TaskStatusChip(status),
            ]),
            const SizedBox(height: 14),
            Wrap(spacing: 16, runSpacing: 8, children: [
              for (final priority in Priority.values) PriorityMark(priority),
            ]),
            const SizedBox(height: 12),
            const Text(
                'Les couleurs des statuts et des priorités ne changent jamais.',
                style: Type.small),
          ]),
        ),
      ]),
    );
  }
}
