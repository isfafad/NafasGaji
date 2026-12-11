import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../categories/views/categories_screen.dart';
import '../../charts/views/chart_screen.dart';
import '../../ledger/views/ledger_screen.dart';
import '../../settings/views/settings_screen.dart';

/// Notifier holding the active Bottom Navigation tab index.
class ShellTabViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) {
    if (state != index) {
      state = index;
    }
  }
}

final shellTabProvider = NotifierProvider<ShellTabViewModel, int>(
  ShellTabViewModel.new,
);

/// Root application shell providing a sleek 4-tab Bottom Navigation Bar:
/// Beranda | Grafik | Kategori | Pengaturan.
class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  static const _tabs = <Widget>[
    LedgerScreen(),
    ChartScreen(),
    CategoriesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentIndex = ref.watch(shellTabProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            ref.read(shellTabProvider.notifier).setTab(index);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined, size: 22),
              selectedIcon: const Icon(Icons.receipt_long_rounded, size: 22),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.pie_chart_outline_rounded, size: 22),
              selectedIcon: const Icon(Icons.pie_chart_rounded, size: 22),
              label: l10n.navCharts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.label_outline_rounded, size: 22),
              selectedIcon: const Icon(Icons.label_rounded, size: 22),
              label: l10n.navCategories,
            ),
            NavigationDestination(
              icon: const Icon(Icons.tune_outlined, size: 22),
              selectedIcon: const Icon(Icons.tune_rounded, size: 22),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
