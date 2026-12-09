import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';

/// Immutable UI state for app-wide accessibility & appearance settings.
class SettingsState {
  const SettingsState({
    required this.locale,
    required this.themeMode,
  });

  final Locale locale;
  final ThemeMode themeMode;

  bool get isDarkMode => themeMode == ThemeMode.dark;
  bool get isIndonesian => locale.languageCode == 'id';

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// ViewModel managing language switching (default `id`, toggle `en`) and
/// Light/Dark theme switching.
class SettingsViewModel extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return SettingsState(
      locale: Locale(prefs.getLocaleCode()),
      themeMode: prefs.getThemeMode(),
    );
  }

  Future<void> setLocale(String languageCode) async {
    if (state.locale.languageCode == languageCode) return;
    state = state.copyWith(locale: Locale(languageCode));
    await ref.read(preferencesServiceProvider).setLocaleCode(languageCode);
  }

  Future<void> toggleLanguage() async {
    final nextCode = state.isIndonesian ? 'en' : 'id';
    await setLocale(nextCode);
  }

  Future<void> setDarkMode(bool isDark) async {
    final nextMode = isDark ? ThemeMode.dark : ThemeMode.light;
    if (state.themeMode == nextMode) return;
    state = state.copyWith(themeMode: nextMode);
    await ref.read(preferencesServiceProvider).setDarkMode(isDark);
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!state.isDarkMode);
  }
}

final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, SettingsState>(
  SettingsViewModel.new,
);
