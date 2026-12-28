import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/navigation.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';
import 'rights_page.dart';

final _pendingProvider =
    FutureProvider.autoDispose.family<List<Json>, String>((ref, id) async {
  final answer =
      await ref.watch(apiProvider).get('/v1/projects/$id/invitations');
  return (answer['invitations'] as List).cast<Json>();
});

/// Who takes part in a site, by role.
class PeoplePage extends ConsumerWidget {
  const PeoplePage({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crew = ref.watch(crewProvider(projectId));
    final access = ref.watch(accessProvider(projectId));
    final canInvite = access?.can(Permission.memberInvite) ?? false;
    final pending = canInvite
        ? ref.watch(_pendingProvider(projectId)).valueOrNull ?? const <Json>[]
        : const <Json>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Intervenants')),
      body: ListView(padding: pagePadding(context, top: 4), children: [
        if (canInvite)
          FilledButton.icon(
            onPressed: () async {
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) =>
                    InviteSheet(projectId: projectId, role: access!.role),
              );
              ref.invalidate(_pendingProvider(projectId));
            },
            icon: const Icon(PhosphorIconsBold.userPlus),
            label: const Text('Inviter un intervenant'),
          ),
        for (final role in Role.values)
          if (crew.active.any((m) => m.role == role)) ...[
            SectionTitle(role.label),
            SheetList(children: [
              for (final member in crew.active.where((m) => m.role == role))
                ListTile(
                  minTileHeight: 70,
                  leading: Initials(member.name, size: 44),
                  title: Text(member.name, style: Type.strong),
                  subtitle: Text([
                    if (member.company.isNotEmpty) member.company,
                    if (member.lot.isNotEmpty) member.lot,
                    member.email,
                  ].join('\n')),
                  trailing: access?.can(Permission.memberManage) ?? false
                      ? IconButton(
                          tooltip: 'Gérer ${member.name}',
                          icon: const Icon(PhosphorIconsBold.dotsThree),
                          onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => _MemberSheet(member: member),
                          ),
                        )
                      : null,
                ),
            ]),
          ],
        if (pending.isNotEmpty) ...[
          const SectionTitle('Invitations en attente'),
          SheetList(children: [
            for (final invitation in pending)
              ListTile(
                minTileHeight: 64,
                title: Text(invitation['email'] as String, style: Type.strong),
                subtitle: Text(
                    '${enumByName(Role.values, invitation['role'], Role.entreprise).label}, '
                    'valable jusqu\'au ${shortDay(DateTime.parse(invitation['expiresAt'] as String).toLocal())}'),
                trailing: IconButton(
                  tooltip: "Annuler l'invitation",
                  icon: const Icon(PhosphorIconsRegular.x),
                  onPressed: () => attempt(context, () async {
                    await ref.read(apiProvider).delete(
                        '/v1/projects/$projectId/invitations/${invitation['id']}');
                    ref.invalidate(_pendingProvider(projectId));
                  }),
                ),
              ),
          ]),
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => open(context, RightsPage(role: access?.role)),
          icon: const Icon(PhosphorIconsRegular.shieldCheck),
          label: const Text('Qui peut faire quoi ?'),
        ),
      ]),
    );
  }
}

class InviteSheet extends ConsumerStatefulWidget {
  const InviteSheet({super.key, required this.projectId, required this.role});
  final String projectId;
  final Role role;
  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> {
  final _email = TextEditingController();
  final _lot = TextEditingController();
  late Role _role = invitableRoles(widget.role).last;
  String? _error;
  String? _code;

  @override
  void dispose() {
    _email.dispose();
    _lot.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final problem = checkEmail(_email.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    try {
      final answer = await ref.read(apiProvider).post(
          '/v1/projects/${widget.projectId}/invitations',
          {'email': _email.text, 'role': _role.name, 'lot': _lot.text});
      if (mounted) setState(() => _code = answer['code'] as String);
    } on ApiFailure catch (failure) {
      if (!failure.fields.containsKey('email')) rethrow;
      if (mounted) setState(() => _error = failure.fields['email']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final code = _code;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(gutter + 6, 0, gutter + 6,
          24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: code != null
            ? [
                const Text('Invitation prête', style: Type.title),
                const SizedBox(height: 8),
                Text(
                    'Transmettez ce code à ${_email.text.trim()}. Il fonctionne '
                    'une seule fois, avec cette adresse, pendant 14 jours. '
                    'Il ne sera plus affiché ensuite.',
                    style: Type.body.copyWith(color: palette.inkSoft)),
                const SizedBox(height: 18),
                SelectableText('${code.substring(0, 5)} ${code.substring(5)}',
                    textAlign: TextAlign.center,
                    style: Type.figure.copyWith(
                        fontSize: 34,
                        letterSpacing: 2,
                        color: palette.accentInk)),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => Share.share(
                      'Vous êtes invité à rejoindre notre chantier sur Cordeau.\n'
                      'Créez un compte avec cette adresse e-mail, puis '
                      'saisissez le code $code dans Chantiers > Rejoindre.\n'
                      'Serveur : ${ref.read(apiProvider).base}'),
                  icon: const Icon(PhosphorIconsBold.shareNetwork),
                  label: const Text('Partager'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(PhosphorIconsRegular.copy),
                  label: const Text('Copier le code et fermer'),
                ),
              ]
            : [
                const Text('Inviter un intervenant', style: Type.title),
                const SizedBox(height: 18),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                      labelText: 'Adresse e-mail', errorText: _error),
                ),
                const SizedBox(height: 18),
                const Text('Rôle', style: Type.label),
                const SizedBox(height: 8),
                ChoiceBar<Role>(
                  values: invitableRoles(widget.role),
                  label: (r) => r.label,
                  selected: _role,
                  onSelected: (r) => setState(() => _role = r),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _lot,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                      labelText: "Corps d'état ou mission",
                      hintText: 'Gros œuvre'),
                ),
                const SizedBox(height: 8),
                ActionButton(label: 'Créer le code', onPressed: _invite),
              ],
      ),
    );
  }
}

class _MemberSheet extends ConsumerStatefulWidget {
  const _MemberSheet({required this.member});
  final Member member;
  @override
  ConsumerState<_MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends ConsumerState<_MemberSheet> {
  late Role _role = widget.member.role;

  @override
  Widget build(BuildContext context) {
    final engine = ref.read(syncEngineProvider);
    final member = widget.member;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(gutter + 6, 0, gutter + 6, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(member.name, style: Type.title),
          const SizedBox(height: 16),
          ChoiceBar<Role>(
            values: Role.values,
            label: (r) => r.label,
            selected: _role,
            onSelected: (r) => setState(() => _role = r),
          ),
          const SizedBox(height: 18),
          ActionButton(
            label: 'Changer le rôle',
            onPressed: _role == member.role
                ? null
                : () async {
                    final navigator = Navigator.of(context);
                    await engine.update(
                        EntityType.member, member.json, {'role': _role.name});
                    navigator.pop();
                  },
          ),
          const SizedBox(height: 10),
          ActionButton(
            quiet: true,
            label: 'Retirer du chantier',
            icon: PhosphorIconsRegular.userMinus,
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (!await confirm(context,
                  title: 'Retirer ${member.name} ?',
                  text: "Cette personne perdra aussitôt l'accès au chantier. "
                      'Ses contributions restent.',
                  action: 'Retirer',
                  danger: true)) {
                return;
              }
              await engine.delete(EntityType.member, member.json);
              navigator.pop();
            },
          ),
        ],
      ),
    );
  }
}
