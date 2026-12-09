import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../categories/views/categories_screen.dart';
import '../view_models/settings_view_model.dart';

/// App settings screen: Language switch (ID default / EN), Light & Dark mode
/// toggle, and Category Management entry point.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language Accessibility Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.translate_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          l10n.language,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment<String>(
                        value: 'id',
                        label: Text(l10n.indonesian),
                        icon: const Icon(Icons.language),
                      ),
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text(l10n.english),
                        icon: const Icon(Icons.language),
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
          const SizedBox(height: 12),

          // Appearance / Light & Dark Mode Toggle
          Card(
            child: SwitchListTile(
              secondary: Icon(
                settings.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                settings.isDarkMode ? l10n.darkMode : l10n.lightMode,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(l10n.themeToggleSubtitle),
              value: settings.isDarkMode,
              onChanged: (value) => vm.setDarkMode(value),
            ),
          ),
          const SizedBox(height: 12),

          // Manage Categories
          Card(
            child: ListTile(
              leading: Icon(
                Icons.category_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                l10n.manageCategories,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CategoriesScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Accessibility Info Banner
          Card(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.accessibility_new_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.accessibilityNote,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
