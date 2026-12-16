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

/// Root application shell providing a sleek floating rounded 4-tab Bottom
/// Navigation dock: Beranda | Grafik | Kategori | Pengaturan.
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
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.65 : 0.75,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: NavigationBar(
                selectedIndex: currentIndex,
                onDestinationSelected: (index) {
                  ref.read(shellTabProvider.notifier).setTab(index);
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.receipt_long_outlined, size: 21),
                    selectedIcon:
                        const Icon(Icons.receipt_long_rounded, size: 21),
                    label: l10n.navHome,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.pie_chart_outline_rounded, size: 21),
                    selectedIcon: const Icon(Icons.pie_chart_rounded, size: 21),
                    label: l10n.navCharts,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.label_outline_rounded, size: 21),
                    selectedIcon: const Icon(Icons.label_rounded, size: 21),
                    label: l10n.navCategories,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.tune_outlined, size: 21),
                    selectedIcon: const Icon(Icons.tune_rounded, size: 21),
                    label: l10n.navSettings,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
