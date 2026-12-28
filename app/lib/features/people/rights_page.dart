import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';

/// The permission matrix itself, read from the table the server enforces.
class RightsPage extends StatefulWidget {
  const RightsPage({super.key, this.role});
  final Role? role;
  @override
  State<RightsPage> createState() => _RightsPageState();
}

class _RightsPageState extends State<RightsPage> {
  late Role _role = widget.role ?? Role.maitreOuvrage;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Droits par rôle')),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        ChoiceBar<Role>(
          values: Role.values,
          label: (r) => r == widget.role ? '${r.label} (vous)' : r.label,
          selected: _role,
          onSelected: (r) => setState(() => _role = r),
        ),
        const SizedBox(height: 18),
        SheetList(children: [
          for (final permission in Permission.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(children: [
                Expanded(
                    child: Text(permission.label,
                        style: Type.body.copyWith(fontSize: 15))),
                const SizedBox(width: 12),
                switch (scopeOf(_role, permission)) {
                  Scope.all => ToneChip('Oui', palette.green,
                      icon: PhosphorIconsBold.check),
                  Scope.own => ToneChip('Les siens', palette.blue,
                      icon: PhosphorIconsBold.user),
                  Scope.none => ToneChip('Non', palette.neutral,
                      icon: PhosphorIconsBold.minus),
                },
              ]),
            ),
        ]),
        const SizedBox(height: 14),
        Text(
            '« Les siens » : ce que la personne a créé ou ce qui lui est confié. '
            'Le serveur vérifie ces droits à chaque demande.',
            style: Type.small.copyWith(color: palette.inkSoft)),
      ]),
    );
  }
}
