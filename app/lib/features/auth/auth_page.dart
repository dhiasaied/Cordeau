import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/cord.dart';
import '../../core/widgets/parts.dart';
import '../../data/api_client.dart';
import '../../data/providers.dart';

/// Signing in, or opening an account.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});
  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  bool _creating = false;
  bool _showPassword = false;
  bool _editServer = false;
  Map<String, String> _errors = {};
  late final _server = TextEditingController(
      text: ref.read(sessionProvider.notifier).lastServer);
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    for (final c in [_server, _name, _company, _email, _password, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final errors = <String, String>{
      if (checkServerAddress(_server.text) case final problem?)
        'server': problem,
      if (checkEmail(_email.text) case final problem?) 'email': problem,
      if (_creating && _name.text.trim().isEmpty) 'name': 'Indiquez votre nom.',
      if (_creating)
        if (checkPassword(_password.text) case final problem?)
          'password': problem,
      if (!_creating && _password.text.isEmpty)
        'password': 'Indiquez votre mot de passe.',
    };
    setState(() {
      _errors = errors;
      if (errors.containsKey('server')) _editServer = true;
    });
    if (errors.isNotEmpty) return;
    final session = ref.read(sessionProvider.notifier);
    try {
      if (_creating) {
        await session.register(_server.text, {
          'name': _name.text,
          'company': _company.text,
          'email': _email.text,
          'password': _password.text,
          if (_code.text.trim().isNotEmpty) 'code': _code.text,
        });
      } else {
        await session.login(_server.text, _email.text, _password.text);
      }
    } on ApiFailure catch (failure) {
      if (failure.fields.isEmpty || !mounted) rethrow;
      setState(() => _errors = failure.fields);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        StatusBarOn(palette.accent,
            child: Container(
              color: palette.accent,
              padding: EdgeInsets.fromLTRB(
                  0, MediaQuery.paddingOf(context).top + 44, 0, 34),
              child: Reading(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: gutter + 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cordeau',
                          style: Type.figure
                              .copyWith(color: palette.onAccent, fontSize: 46)),
                      const SizedBox(height: 12),
                      Cord(
                          progress: 1,
                          height: 34,
                          color: palette.onAccent,
                          track: palette.onAccent,
                          semanticLabel: ''),
                      const SizedBox(height: 12),
                      Text('Tout le chantier sur une même ligne.',
                          style:
                              Type.section.copyWith(color: palette.onAccent)),
                    ],
                  ),
                ),
              ),
            )),
        Reading(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter + 6, 26, gutter + 6, 40),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_creating ? 'Créer un compte' : 'Se connecter',
                      style: Type.title),
                  const SizedBox(height: 20),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Column(children: [
                      if (_creating) ...[
                        _field(_name, 'Nom et prénom', 'name',
                            hints: const [AutofillHints.name], words: true),
                        _field(_company, 'Entreprise ou organisme', 'company',
                            hints: const [AutofillHints.organizationName],
                            words: true),
                      ],
                    ]),
                  ),
                  _field(_email, 'Adresse e-mail', 'email',
                      hints: const [AutofillHints.email],
                      keyboard: TextInputType.emailAddress),
                  _field(_password, 'Mot de passe', 'password',
                      hints: [
                        _creating
                            ? AutofillHints.newPassword
                            : AutofillHints.password
                      ],
                      secret: true,
                      help: _creating
                          ? '10 caractères au minimum. Une courte phrase convient très bien.'
                          : null),
                  if (_creating)
                    _field(_code, "Code d'invitation", 'code',
                        help:
                            'Demandé par certains serveurs. Sinon, laissez vide.'),
                  const SizedBox(height: 6),
                  ActionButton(
                      label: _creating ? 'Créer mon compte' : 'Se connecter',
                      onPressed: _submit),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => setState(() {
                      _creating = !_creating;
                      _errors = {};
                    }),
                    child: Text(
                        _creating ? "J'ai déjà un compte" : 'Créer un compte'),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  if (_editServer)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: _field(_server, 'Adresse du serveur', 'server',
                          keyboard: TextInputType.url),
                    )
                  else
                    TextButton.icon(
                      onPressed: () => setState(() => _editServer = true),
                      icon: const Icon(PhosphorIconsRegular.hardDrives),
                      label: Text('Serveur : ${_server.text}',
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _field(TextEditingController controller, String label, String field,
          {List<String> hints = const [],
          TextInputType? keyboard,
          bool secret = false,
          bool words = false,
          String? help}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextField(
          controller: controller,
          autofillHints: hints,
          keyboardType: keyboard,
          obscureText: secret && !_showPassword,
          autocorrect: words,
          enableSuggestions: words,
          textCapitalization:
              words ? TextCapitalization.words : TextCapitalization.none,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_errors.containsKey(field)) {
              setState(() => _errors = {..._errors}..remove(field));
            }
          },
          decoration: InputDecoration(
            labelText: label,
            errorText: _errors[field],
            helperText: help,
            helperMaxLines: 3,
            suffixIcon: secret
                ? IconButton(
                    tooltip: _showPassword
                        ? 'Masquer le mot de passe'
                        : 'Afficher le mot de passe',
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(_showPassword
                        ? PhosphorIconsRegular.eyeSlash
                        : PhosphorIconsRegular.eye),
                  )
                : null,
          ),
        ),
      );
}
