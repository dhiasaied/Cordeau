import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/palette.dart';
import 'core/theme/theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/parts.dart';
import 'data/providers.dart';
import 'features/auth/auth_page.dart';
import 'features/documents/document_page.dart';
import 'features/home/home_page.dart';
import 'features/journal/journal_page.dart';
import 'features/meetings/meeting_page.dart';
import 'features/observations/observation_page.dart';
import 'features/photos/photo_page.dart';
import 'features/schedule/intervention_page.dart';
import 'features/sites/site_page.dart';
import 'features/tasks/task_page.dart';
import 'features/visits/visit_page.dart';

typedef _RecordPage = Widget Function(String projectId, String id);

final Map<String, _RecordPage> _recordPages = {
  'tache': (site, id) => TaskPage(projectId: site, id: id),
  'intervention': (site, id) => InterventionPage(projectId: site, id: id),
  'document': (site, id) => DocumentPage(projectId: site, id: id),
  'observation': (site, id) => ObservationPage(projectId: site, id: id),
  'journal': (site, id) => JournalPage(projectId: site, id: id),
  'photo': (site, id) => PhotoPage(projectId: site, id: id),
  'visite': (site, id) => VisitPage(projectId: site, id: id),
  'reunion': (site, id) => MeetingPage(projectId: site, id: id),
};

final routerProvider = Provider<GoRouter>((ref) {
  final signedIn = ValueNotifier(ref.read(accountProvider) != null);
  ref.listen(accountProvider, (_, next) => signedIn.value = next != null);
  final router = GoRouter(
    refreshListenable: signedIn,
    redirect: (_, state) {
      final atDoor = state.matchedLocation == '/connexion';
      if (!signedIn.value) return atDoor ? null : '/connexion';
      return atDoor ? '/' : null;
    },
    routes: [
      GoRoute(path: '/connexion', builder: (_, __) => const AuthPage()),
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
        path: '/chantier/:site',
        builder: (_, state) => SitePage(id: state.pathParameters['site']!),
        routes: [
          for (final MapEntry(key: path, value: page) in _recordPages.entries)
            GoRoute(
              path: '$path/:id',
              builder: (_, state) => page(
                  state.pathParameters['site']!, state.pathParameters['id']!),
            ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    signedIn.dispose();
  });
  return router;
});

class CordeauApp extends ConsumerWidget {
  const CordeauApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(themeProvider);
    return MaterialApp.router(
      title: 'Cordeau',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: buildTheme(Palette.from(choice.color, dark: false)),
      darkTheme: buildTheme(Palette.from(choice.color, dark: true)),
      themeMode: choice.mode,
      themeAnimationDuration: const Duration(milliseconds: 180),
      builder: (context, child) =>
          StatusBarOn(Theme.of(context).scaffoldBackgroundColor, child: child!),
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
