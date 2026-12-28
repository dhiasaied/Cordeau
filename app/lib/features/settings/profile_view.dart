import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';
import '../people/rights_page.dart';
import 'appearance_page.dart';
import 'outbox_page.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final palette = Palette.of(context);
    final waiting = ref.watch(outboxProvider).valueOrNull?.length ?? 0;
    Widget row(IconData icon, String title, Widget page, [String? detail]) =>
        ListTile(
          minTileHeight: 64,
          leading: Icon(icon),
          title: Text(title, style: Type.strong),
          subtitle: detail == null ? null : Text(detail),
          trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
          onTap: () => open(context, page),
        );
    return ListView(
      padding:
          pagePadding(context, top: MediaQuery.paddingOf(context).top + 22),
      children: [
        Row(children: [
          Initials(profile.name, size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: Type.title),
                const SizedBox(height: 2),
                Text(
                    [
                      if (profile.company.isNotEmpty) profile.company,
                      profile.email,
                    ].join('\n'),
                    style: Type.small.copyWith(color: palette.inkSoft)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 24),
        SheetList(children: [
          row(PhosphorIconsRegular.userCircle, 'Mes coordonnées',
              const _DetailsPage()),
          row(PhosphorIconsRegular.lockKey, 'Mot de passe',
              const _PasswordPage()),
          row(PhosphorIconsRegular.palette, 'Apparence', const AppearancePage(),
              'Couleur du thème, clair ou sombre'),
          row(
              PhosphorIconsRegular.cloudArrowUp,
              'Synchronisation',
              const OutboxPage(),
              waiting == 0 ? 'Rien en attente' : 'En attente : $waiting'),
          row(PhosphorIconsRegular.shieldCheck, 'Droits par rôle',
              const RightsPage()),
        ]),
        const SizedBox(height: 20),
        ActionButton(
          quiet: true,
          label: 'Se déconnecter',
          icon: PhosphorIconsRegular.signOut,
          onPressed: () async {
            final leave = await confirm(context,
                title: 'Se déconnecter ?',
                text: waiting == 0
                    ? 'Les chantiers seront effacés de cet appareil et reviendront à la prochaine connexion.'
                    : '$waiting saisie(s) ne sont pas encore envoyées et seront perdues. '
                        'Synchronisez avant de vous déconnecter pour les garder.',
                action:
                    waiting == 0 ? 'Se déconnecter' : 'Tout perdre et sortir',
                danger: waiting > 0);
            if (leave) await ref.read(accountActionsProvider).logout();
          },
        ),
        const SizedBox(height: 18),
        Text('Cordeau 1.0.0\n${ref.watch(sessionProvider)?.server ?? ''}',
            textAlign: TextAlign.center,
            style: Type.small.copyWith(color: palette.inkSoft)),
      ],
    );
  }
}

class _DetailsPage extends ConsumerStatefulWidget {
  const _DetailsPage();
  @override
  ConsumerState<_DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends ConsumerState<_DetailsPage> {
  late final _profile = ref.read(profileProvider);
  late final _name = TextEditingController(text: _profile.name);
  late final _company = TextEditingController(text: _profile.company);
  late final _phone = TextEditingController(text: _profile.phone);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mes coordonnées')),
        body: ListView(padding: pagePadding(context), children: [
          TextField(
              controller: _name,
              maxLength: 120,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nom', errorText: _error)),
          const SizedBox(height: 10),
          TextField(
              controller: _company,
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(labelText: 'Entreprise ou organisme')),
          const SizedBox(height: 10),
          TextField(
              controller: _phone,
              maxLength: 30,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone')),
          const SizedBox(height: 16),
          ActionButton(
            label: 'Enregistrer',
            onPressed: () async {
              if (_name.text.trim().isEmpty) {
                setState(() => _error = 'Indiquez votre nom.');
                return;
              }
              final navigator = Navigator.of(context);
              await ref.read(accountActionsProvider).updateProfile({
                'name': _name.text.trim(),
                'company': _company.text.trim(),
                'phone': _phone.text.trim(),
              });
              navigator.pop();
            },
          ),
          const SizedBox(height: 12),
          const Text(
              'Ces coordonnées sont visibles par les intervenants de vos chantiers.',
              textAlign: TextAlign.center,
              style: Type.small),
        ]),
      );
}

class _PasswordPage extends ConsumerStatefulWidget {
  const _PasswordPage();
  @override
  ConsumerState<_PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends ConsumerState<_PasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mot de passe')),
        body: ListView(padding: pagePadding(context), children: [
          TextField(
              controller: _current,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                  labelText: 'Mot de passe actuel',
                  errorText: _errors['currentPassword'])),
          const SizedBox(height: 16),
          TextField(
              controller: _next,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                  labelText: 'Nouveau mot de passe',
                  helperText: '10 caractères au minimum.',
                  errorText: _errors['newPassword'])),
          const SizedBox(height: 22),
          ActionButton(
            label: 'Changer le mot de passe',
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref.read(apiProvider).post('/v1/me/password', {
                  'currentPassword': _current.text,
                  'newPassword': _next.text,
                });
              } on ApiFailure catch (failure) {
                if (failure.fields.isEmpty) rethrow;
                if (mounted) setState(() => _errors = failure.fields);
                return;
              }
              navigator.pop();
              say(messenger,
                  'Mot de passe changé. Vos autres appareils sont déconnectés.');
            },
          ),
        ]),
      );
}
