import 'package:cordeau_core/cordeau_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/format.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/parts.dart';
import '../../data/providers.dart';

/// The messages about one record, and the field to add one. They need a
/// connection: an exchange nobody receives is not an exchange.
class Discussion extends ConsumerStatefulWidget {
  const Discussion(
      {super.key,
      required this.projectId,
      required this.type,
      required this.id});
  final String projectId;
  final EntityType type;
  final String id;
  @override
  ConsumerState<Discussion> createState() => _DiscussionState();
}

class _DiscussionState extends ConsumerState<Discussion> {
  static const _shown = 20;
  final _text = TextEditingController();
  bool _all = false;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final sent = await attempt(
        context,
        () => ref
                .read(syncEngineProvider)
                .create(EntityType.comment, widget.projectId, {
              'parentType': widget.type.name,
              'parentId': widget.id,
              'body': body,
            }));
    if (!mounted) return;
    setState(() => _sending = false);
    // A message that did not leave stays in the field.
    if (sent) _text.clear();
  }

  Future<void> _remove(Comment comment) async {
    if (await confirm(context,
            title: 'Supprimer ce message ?',
            text: 'Il disparaîtra pour tout le monde.',
            action: 'Supprimer',
            danger: true) &&
        mounted) {
      await attempt(
          context,
          () => ref
              .read(syncEngineProvider)
              .delete(EntityType.comment, comment.json));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final crew = ref.watch(crewProvider(widget.projectId));
    final now = ref.read(clockProvider)();
    final me = ref.watch(profileProvider).id;
    final messages = [
      for (final c in watchRecords(
              ref, EntityType.comment, widget.projectId, Comment.new) ??
          const <Held<Comment>>[])
        if (c.value.parentId == widget.id) c.value,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final earlier = _all ? 0 : (messages.length - _shown).clamp(0, 1 << 30);
    final canWrite =
        ref.watch(accessProvider(widget.projectId))?.can(Permission.comment) ??
            false;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (earlier > 0)
        TextButton(
            onPressed: () => setState(() => _all = true),
            child: Text(
                'Afficher ${plural(earlier, 'message précédent', 'messages précédents')}')),
      for (final message in messages.skip(earlier))
        Padding(
          key: ValueKey(message.id),
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Initials(crew.nameOf(message.createdBy), size: 38),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(
                        text: crew.nameOf(message.createdBy),
                        style: Type.strong.copyWith(fontSize: 15)),
                    TextSpan(
                        text: '  ${momentText(message.createdAt, now)}',
                        style: Type.small
                            .copyWith(color: palette.inkSoft, fontSize: 13)),
                  ])),
                  const SizedBox(height: 2),
                  Text(message.body, style: Type.body.copyWith(fontSize: 15.5)),
                ],
              ),
            ),
            if (message.createdBy == me)
              IconButton(
                  tooltip: 'Supprimer mon message',
                  onPressed: () => _remove(message),
                  icon: Icon(PhosphorIconsRegular.trash,
                      size: 19, color: palette.inkSoft)),
          ]),
        ),
      if (canWrite)
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(4000)],
              decoration: const InputDecoration(hintText: 'Écrire un message'),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox.square(
            dimension: 54,
            child: IconButton.filled(
              tooltip: 'Envoyer',
              onPressed: _sending ? null : _send,
              style: IconButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.onAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              icon: const Icon(PhosphorIconsFill.paperPlaneRight),
            ),
          ),
        ]),
    ]);
  }
}

/// The general discussion of a site.
class DiscussionPage extends StatelessWidget {
  const DiscussionPage({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Discussion du chantier')),
        body: ListView(
          reverse: true,
          padding: pagePadding(context),
          children: [
            Discussion(
                projectId: projectId, type: EntityType.project, id: projectId),
          ],
        ),
      );
}
