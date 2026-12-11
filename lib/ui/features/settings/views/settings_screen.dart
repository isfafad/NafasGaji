import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_view_model.dart';
import '../../accounts/views/account_selector_sheet.dart';
import '../view_models/settings_view_model.dart';

/// Settings tab inside [MainShellScreen]:
/// - Manage Financial Accounts
/// - App Language switch (Bahasa Indonesia default / English)
/// - Light / Dark theme toggle
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _openAccountsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AccountSelectorSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);
    final activeAccount = ref.watch(activeAccountSummaryProvider)?.account;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Text(l10n.settings),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // 1. Manage Accounts shortcut
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 20,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                l10n.manageAccounts,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                activeAccount != null
                    ? '${l10n.activeAccountLabel}: ${activeAccount.name}'
                    : l10n.manageAccountsSubtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, size: 20),
              onTap: () => _openAccountsSheet(context),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Language Section (Bahasa Indonesia / Bahasa Inggris)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.translate_rounded,
                        size: 19,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.language,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: [
                      ButtonSegment<String>(
                        value: 'id',
                        label: Text(
                          l10n.indonesian,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text(
                          l10n.english,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                    selected: <String>{settings.locale.languageCode},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        vm.setLocale(selection.first);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 3. Appearance / Light & Dark Mode Toggle
          Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 2,
              ),
              secondary: Icon(
                settings.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                settings.isDarkMode ? l10n.darkMode : l10n.lightMode,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                l10n.themeToggleSubtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              value: settings.isDarkMode,
              onChanged: (value) => vm.setDarkMode(value),
            ),
          ),
        ],
      ),
    );
  }
}
