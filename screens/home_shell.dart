import 'package:flutter/material.dart';

import '../services/auth_controller.dart';
import 'data_screen.dart';
import 'profil_screen.dart';
import 'ringkasan_screen.dart';
import 'tiket_list_screen.dart';

/// Kerangka navigasi utama. Tab Ringkasan hanya tampil untuk teknisi.
/// Responsive: menu bawah di HP, menu samping (rail) di layar lebar/tablet.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = AuthController.instance.user!;
    final tabs = <_Tab>[
      _Tab('Tiket', Icons.confirmation_number_outlined,
          Icons.confirmation_number_rounded, const TiketListScreen()),
      _Tab('Data', Icons.inventory_2_outlined, Icons.inventory_2_rounded,
          const DataScreen()),
      if (user.isTeknisi)
        _Tab('Ringkasan', Icons.insights_outlined, Icons.insights_rounded,
            const RingkasanScreen()),
      _Tab('Profil', Icons.person_outline_rounded, Icons.person_rounded,
          const ProfilScreen()),
    ];
    if (_index >= tabs.length) _index = 0;

    // Widget dibuat ulang tiap pindah tab sehingga data selalu terbaru.
    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: KeyedSubtree(key: ValueKey(_index), child: tabs[_index].page),
    );

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth >= 720) {
        return Scaffold(
          body: Row(children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: tabs
                  .map((t) => NavigationRailDestination(
                      icon: Icon(t.icon),
                      selectedIcon: Icon(t.activeIcon),
                      label: Text(t.label)))
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ]),
        );
      }
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: tabs
              .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.activeIcon),
                  label: t.label))
              .toList(),
        ),
      );
    });
  }
}

class _Tab {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;
  _Tab(this.label, this.icon, this.activeIcon, this.page);
}
