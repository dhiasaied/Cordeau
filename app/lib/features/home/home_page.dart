import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/widgets/cord_bar.dart';
import '../../data/providers.dart';
import '../notices/notices_view.dart';
import '../settings/profile_view.dart';
import '../sites/sites_view.dart';
import 'today_view.dart';

/// The four areas that do not belong to one site.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _tab == 0,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) setState(() => _tab = 0);
        },
        child: Scaffold(
          body: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                0 => TodayView(onSites: () => setState(() => _tab = 1)),
                1 => const SitesView(),
                2 => const NoticesView(),
                _ => const ProfileView(),
              },
            ),
          ),
          bottomNavigationBar: CordBar(
            index: _tab,
            onSelected: (tab) => setState(() => _tab = tab),
            items: [
              const BarItem("Aujourd'hui", PhosphorIconsRegular.sun,
                  PhosphorIconsFill.sun),
              const BarItem('Chantiers', PhosphorIconsRegular.barricade,
                  PhosphorIconsFill.barricade),
              BarItem('Notifications', PhosphorIconsRegular.bell,
                  PhosphorIconsFill.bell,
                  badge: ref.watch(unreadProvider)),
              const BarItem(
                  'Profil', PhosphorIconsRegular.user, PhosphorIconsFill.user),
            ],
          ),
        ),
      );
}
